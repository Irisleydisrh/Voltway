// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => 'Idioma';

  @override
  String get languageSettings => 'Configurações de idioma';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get loginButton => 'Entrar';

  @override
  String get loginEmail => 'Endereço de e-mail';

  @override
  String get loginPassword => 'Senha';

  @override
  String get loginForgotPassword => 'Esqueceu sua senha?';

  @override
  String get loginNoAccount => 'Não tem conta? Cadastre-se';

  @override
  String get registerTitle => 'Criar conta';

  @override
  String get registerButton => 'Cadastrar-se';

  @override
  String get registerName => 'Nome completo';

  @override
  String get registerEmail => 'Endereço de e-mail';

  @override
  String get registerPassword => 'Senha';

  @override
  String get registerConfirmPassword => 'Confirmar senha';

  @override
  String get registerHaveAccount => 'Já tem conta? Entrar';

  @override
  String get welcomeTitle => 'Bem-vindo ao Voltway';

  @override
  String get welcomeSubtitle => 'Sua rede de carregamento inteligente';

  @override
  String get welcomeLogin => 'Entrar';

  @override
  String get welcomeRegister => 'Criar conta';

  @override
  String get dashboardTitle => 'Painel Principal';

  @override
  String get dashboardMap => 'Mapa';

  @override
  String get dashboardVehicle => 'Veículo';

  @override
  String get dashboardProfile => 'Perfil';

  @override
  String get mapTitle => 'Estações de Carregamento';

  @override
  String get mapSearch => 'Buscar estações...';

  @override
  String get mapFilter => 'Filtrar';

  @override
  String get mapAvailable => 'Disponível';

  @override
  String get mapPartial => 'Parcial';

  @override
  String get mapFull => 'Lotada';

  @override
  String get mapMaintenance => 'Manutenção';

  @override
  String get mapStationStatus => 'Status das Estações';

  @override
  String get mapBookStation => 'Reservar';

  @override
  String get mapDirections => 'Como chegar';

  @override
  String get mapConnectors => 'Conectores';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available de $total disponíveis';
  }

  @override
  String get reservationTitle => 'Reservar Ponto de Carregamento';

  @override
  String get reservationDate => 'Data da Reserva';

  @override
  String get reservationTime => 'Hora de Início';

  @override
  String get reservationDuration => 'Duração';

  @override
  String get reservationNotes => 'Notas Adicionais (Opcional)';

  @override
  String get reservationConfirm => 'Confirmar Reserva';

  @override
  String get reservationCancel => 'Cancelar';

  @override
  String get reservationSuccess => 'Reserva criada com sucesso';

  @override
  String get reservationStationInfo => 'Informações da Estação';

  @override
  String get chargingActive => 'Carregamento Ativo';

  @override
  String get chargingStop => 'Parar Carregamento';

  @override
  String get chargingEnergy => 'Energia fornecida';

  @override
  String get chargingDuration => 'Duração';

  @override
  String get chargingCost => 'Custo estimado';

  @override
  String get chargingStatus => 'Status do carregamento';

  @override
  String get historyTitle => 'Histórico de Carregamentos';

  @override
  String get historyEmpty => 'Você não tem sessões de carregamento anteriores';

  @override
  String get historySession => 'Sessão de carregamento';

  @override
  String get historyEnergy => 'Energia';

  @override
  String get historyCost => 'Custo';

  @override
  String get historyDuration => 'Duração';

  @override
  String get historyDate => 'Data';

  @override
  String get paymentTitle => 'Pagamento';

  @override
  String get paymentMethods => 'Métodos de Pagamento';

  @override
  String get paymentAddCard => 'Adicionar cartão';

  @override
  String get paymentNoMethods => 'Nenhum método de pagamento salvo';

  @override
  String get paymentStripe => 'Cartão de crédito/débito';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Carteira Voltway';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentPay => 'Pagar';

  @override
  String get vehicleTitle => 'Meu Veículo';

  @override
  String get vehicleAdd => 'Adicionar veículo';

  @override
  String get vehicleBattery => 'Nível de Bateria';

  @override
  String get vehicleRange => 'Autonomia Restante';

  @override
  String get vehicleBrand => 'Marca';

  @override
  String get vehicleModel => 'Modelo';

  @override
  String get vehicleYear => 'Ano';

  @override
  String get vehiclePlate => 'Placa';

  @override
  String get vehicleCapacity => 'Capacidade da bateria (kWh)';

  @override
  String get vehicleSave => 'Salvar';

  @override
  String get vehicleNoVehicle => 'Nenhum veículo registrado';

  @override
  String get profileTitle => 'Meu Perfil';

  @override
  String get profileEdit => 'Editar perfil';

  @override
  String get profileName => 'Nome';

  @override
  String get profileEmail => 'E-mail';

  @override
  String get profilePhone => 'Telefone';

  @override
  String get profileSave => 'Salvar alterações';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Modo escuro';

  @override
  String get settingsThemeLight => 'Modo claro';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsChargingNotifications => 'Alertas de carregamento';

  @override
  String get settingsSignOut => 'Sair';

  @override
  String get settingsSignOutConfirm => 'Tem certeza que deseja sair?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutConfirmButton => 'Sair';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsSupport => 'Suporte';

  @override
  String get settingsHelp => 'Ajuda e suporte';

  @override
  String get settingsFaq => 'Perguntas frequentes';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsTerms => 'Termos de serviço';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get forgotPasswordTitle => 'Recuperar Senha';

  @override
  String get forgotPasswordSubtitle =>
      'Digite seu e-mail e enviaremos instruções para redefinir sua senha.';

  @override
  String get forgotPasswordButton => 'Enviar link';

  @override
  String get forgotPasswordEmail => 'Endereço de e-mail';

  @override
  String get forgotPasswordForgot => 'Esqueceu sua senha?';

  @override
  String get forgotPasswordSuccess => 'E-mail enviado com sucesso';

  @override
  String get forgotPasswordVerification => 'Código de verificação';

  @override
  String get errorGeneral => 'Ocorreu um erro. Tente novamente.';

  @override
  String get errorNetwork => 'Erro de conexão. Verifique sua internet.';

  @override
  String get errorInvalidEmail => 'O endereço de e-mail não é válido';

  @override
  String get errorRequiredField => 'Este campo é obrigatório';

  @override
  String get errorPasswordMismatch => 'As senhas não coincidem';

  @override
  String get errorPasswordTooShort =>
      'A senha deve ter pelo menos 8 caracteres';

  @override
  String get errorInvalidCredentials => 'E-mail ou senha incorretos';

  @override
  String get loading => 'Carregando...';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get close => 'Fechar';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Próximo';

  @override
  String get back => 'Voltar';

  @override
  String get search => 'Buscar';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Adicionar';
}
