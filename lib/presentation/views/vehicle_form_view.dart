import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:voltway/domain/entities/vehicle.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/repositories/vehicle_repository.dart';
import 'package:voltway/injection_container.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;

  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _batteryCapacityController = TextEditingController();
  final _maxPowerController = TextEditingController();
  final Set<String> _selectedConnectors = {};
  bool _isLoading = false;
  final _authRepository = getIt<AuthRepository>();
  final _vehicleRepository = getIt<VehicleRepository>();

  final List<String> _connectorTypes = [
    'Tipo 1',
    'Tipo 2',
    'CCS',
    'CHAdeMO',
    'GB/T',
  ];

  final RegExp _plateRegExp = RegExp(r'^[A-Z0-9]{6,7}$');
  final int _currentYear = DateTime.now().year;
  final double _maxBatteryCapacity = 200.0; // kWh
  final double _maxPower = 350.0; // kW

  @override
  void initState() {
    super.initState();
    if (widget.vehicle != null) {
      _brandController.text = widget.vehicle!.brand;
      _modelController.text = widget.vehicle!.model;
      _yearController.text = widget.vehicle!.year.toString();
      _licensePlateController.text = widget.vehicle!.plateNumber;
      _batteryCapacityController.text = widget.vehicle!.batteryCapacity.toString();
      _maxPowerController.text = widget.vehicle!.maxChargingPower.toString();
      if (widget.vehicle!.connectorType.isNotEmpty) {
        _selectedConnectors.addAll(
          widget.vehicle!.connectorType
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty),
        );
      }
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _batteryCapacityController.dispose();
    _maxPowerController.dispose();
    super.dispose();
  }

  Future<bool> _isPlateUnique(String plate) async {
    if (widget.vehicle != null && widget.vehicle!.plateNumber == plate) {
      return true;
    }
    return await _vehicleRepository.isPlateUnique(plate);
  }

  Future<void> _saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedConnectors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione al menos un tipo de conector'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _authRepository.getCurrentUser();
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      if (!await _isPlateUnique(_licensePlateController.text)) {
        throw Exception('Ya existe un vehículo registrado con esta placa');
      }

      final now = DateTime.now();
      final vehicle = Vehicle(
        id: widget.vehicle?.id ?? '',
        userId: user.id,
        name: '${_brandController.text.trim()} ${_modelController.text.trim()}',
        brand: _brandController.text.trim(),
        model: _modelController.text.trim(),
        year: int.tryParse(_yearController.text) ?? 0,
        licensePlate: _licensePlateController.text.toUpperCase(),
        plateNumber: _licensePlateController.text.toUpperCase(),
        batteryCapacity: double.parse(_batteryCapacityController.text),
        maxChargingPower: double.parse(_maxPowerController.text),
        connectorType: _selectedConnectors.join(','),
        imageUrl: widget.vehicle?.imageUrl,
        isDefault: widget.vehicle?.isDefault ?? false,
        createdAt: widget.vehicle?.createdAt ?? now,
        updatedAt: now,
      );

      final result = widget.vehicle != null 
          ? await _vehicleRepository.updateVehicle(vehicle)
          : await _vehicleRepository.createVehicle(vehicle);
      
      result.fold(
          (error) => throw Exception(error),
          (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vehículo guardado correctamente'),
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                );
                Navigator.pop(context);
              }
          }
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(
          widget.vehicle == null ? 'Nuevo Vehículo' : 'Editar Vehículo',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Información Básica'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _brandController,
                    label: 'Marca',
                    hint: 'Ej: Tesla, Hyundai, Nissan',
                    icon: Icons.business,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => v?.isEmpty ?? true ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _modelController,
                    label: 'Modelo',
                    hint: 'Ej: Model 3, Ioniq 5, Leaf',
                    icon: Icons.directions_car,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => v?.isEmpty ?? true ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _yearController,
                    label: 'Año',
                    hint: 'Ej: 2023',
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'Campo requerido';
                      final year = int.tryParse(v!);
                      if (year == null || year < 1900 || year > _currentYear + 1) {
                        return 'Año inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _licensePlateController,
                    label: 'Placa',
                    hint: 'Ej: ABC1234',
                    icon: Icons.badge,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                      LengthLimitingTextInputFormatter(7),
                    ],
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'Campo requerido';
                      if (!_plateRegExp.hasMatch(v!.toUpperCase())) {
                        return 'Formato de placa inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Especificaciones Técnicas'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _batteryCapacityController,
                          label: 'Batería (kWh)',
                          hint: '0.0',
                          icon: Icons.battery_full,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                          validator: (v) {
                            if (v?.isEmpty ?? true) return 'Requerido';
                            final val = double.tryParse(v!);
                            if (val == null || val <= 0 || val > _maxBatteryCapacity) {
                              return 'Inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _maxPowerController,
                          label: 'Carga Máx (kW)',
                          hint: '0.0',
                          icon: Icons.speed,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                          validator: (v) {
                            if (v?.isEmpty ?? true) return 'Requerido';
                            final val = double.tryParse(v!);
                            if (val == null || val <= 0 || val > _maxPower) {
                              return 'Inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Tipos de Conector'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _connectorTypes.map((type) {
                      final isSelected = _selectedConnectors.contains(type);
                      return FilterChip(
                        label: Text(
                          type,
                          style: GoogleFonts.poppins(
                            color: isSelected ? Colors.white : AppTheme.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedConnectors.add(type);
                            } else {
                              _selectedConnectors.remove(type);
                            }
                          });
                        },
                        selectedColor: AppTheme.primaryBlue,
                        backgroundColor: AppTheme.surfaceColor,
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryBlue : Colors.white10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveVehicle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              widget.vehicle == null
                                  ? 'Registrar Vehículo'
                                  : 'Guardar Cambios',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryGreen),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryGreen,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppTheme.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          style: GoogleFonts.poppins(color: Colors.white),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.white24, fontSize: 14),
            prefixIcon: Icon(icon, color: AppTheme.primaryBlue, size: 20),
            filled: true,
            fillColor: AppTheme.surfaceColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryBlue),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.errorColor),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}
