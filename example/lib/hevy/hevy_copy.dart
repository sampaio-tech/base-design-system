import 'package:flutter/material.dart';

@immutable
sealed class HevyCopy {
  const HevyCopy();
  static HevyCopy of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'pt'
      ? const PortugueseHevyCopy()
      : const EnglishHevyCopy();
  bool get portuguese;
  List<String> get entries => portuguese
      ? const [
          "Boas-vindas",
          "Criar conta",
          "Preferências",
          "Saúde",
          "Registrar séries",
          "Progresso",
          "Hevy",
          "Descobrir",
          "Comentários",
          "Treinar",
          "Explorar",
          "Superiores A",
          "Treino",
          "Descanso",
          "Finalizar",
          "Perfil",
          "Supino reto",
          "Medidas",
          "Planos",
          "Antes de assinar",
          "Confirmar plano",
        ]
      : const [
          "Welcome",
          "Create account",
          "Preferences",
          "Health",
          "Log sets",
          "Progress",
          "Hevy",
          "Discover",
          "Comments",
          "Train",
          "Explore",
          "Upper A",
          "Workout",
          "Rest",
          "Finish",
          "Profile",
          "Bench press",
          "Measurements",
          "Plans",
          "Before subscribing",
          "Confirm plan",
        ];
  String get demo => portuguese
      ? "Demonstração local. Use apenas dados fictícios. Nenhuma conta será criada e nenhum dado de saúde será acessado."
      : "Local demo. Use sample data only. No account is created and no health data is accessed.";
  String get hero =>
      portuguese ? "Treine com sua comunidade" : "Train with your community";
  List<String> get providers => portuguese
      ? const [
          "Continuar com Apple",
          "Continuar com Google",
          "Continuar com e-mail",
        ]
      : const [
          "Continue with Apple",
          "Continue with Google",
          "Continue with email",
        ];
  String get existing =>
      portuguese ? "Já tem uma conta?" : "Already have an account?";
  String get signIn => portuguese ? "Entrar" : "Sign in";
  String get profile => portuguese ? "Crie seu perfil" : "Create your profile";
  List<String> get fields => portuguese
      ? const ["E-mail", "Senha", "Nome de usuário"]
      : const ["Email", "Password", "Username"];
  String get valid => portuguese
      ? "Formato válido. Disponibilidade não verificada."
      : "Valid format. Availability not checked.";
  List<String> get errors => portuguese
      ? const [
          "Confira o endereço de e-mail.",
          "Use pelo menos 8 caracteres.",
          "Use de 3 a 20 letras, números ou sublinhados.",
        ]
      : const [
          "Check your email address.",
          "Use at least 8 characters.",
          "Use 3 to 20 letters, numbers or underscores.",
        ];
  String get units => portuguese ? "Escolha as unidades" : "Choose your units";
  List<String> get unitNames => portuguese
      ? const ["Peso", "Distância", "Medidas corporais"]
      : const ["Weight", "Distance", "Body measurements"];
  String get inch => portuguese ? "pol" : "in";
  String get unitHelp => portuguese
      ? "Você pode mudar as unidades no perfil."
      : "You can change units in your profile.";
  String get connect => portuguese ? "Conectar" : "Connect";
  String get sync => portuguese ? "Sincronizar" : "Sync";
  String get health =>
      portuguese ? "Conecte seus dados de\nsaúde" : "Connect your health\ndata";
  String get share => portuguese
      ? "Escolha o que compartilhar. Você pode rever suas permissões depois."
      : "Choose what to share. You can review your permissions later.";
  List<String> get permissions => portuguese
      ? const ["Treinos", "Frequência cardíaca", "Peso corporal"]
      : const ["Workouts", "Heart rate", "Body weight"];
  List<String> get details => portuguese
      ? const [
          "Salvar sessões concluídas",
          "Ler durante o treino",
          "Atualizar o histórico",
        ]
      : const [
          "Save completed sessions",
          "Read during workouts",
          "Update history",
        ];
  String get sets => portuguese
      ? "Veja a série anterior\nenquanto treina"
      : "See your previous set\nas you train";
  String get guide => portuguese
      ? "Use o último treino como referência e marque cada série ao terminar."
      : "Use your last workout as a reference and check off each set when you finish.";
  String get bench => portuguese ? "Supino reto" : "Bench press";
  String get equipment => portuguese ? "Peito · Barra" : "Chest · Barbell";
  String get recorded => portuguese
      ? "A segunda série foi registrada."
      : "The second set was logged.";
  String get missing => portuguese
      ? "Marque uma série para ver o progresso."
      : "Complete a set to see progress.";
  String get progress =>
      portuguese ? "Acompanhe suas\ncargas" : "Track your\nweights";
  String get start => portuguese ? "Começar a treinar" : "Start training";
  String get next => portuguese ? "Continuar" : "Continue";
  String get skip => portuguese ? "Pular" : "Skip";
  String get end =>
      portuguese ? "Introdução concluída" : "Introduction complete";
  String get best => portuguese ? "Melhor série" : "Best set";
  String get reps => portuguese ? "repetições" : "reps";
  String get zero => portuguese
      ? "Você repetiu a carga da sessão anterior."
      : "You matched your previous weight.";
  String get history => portuguese ? "Série anterior" : "Previous set";
  String count(int number) =>
      portuguese ? 'Séries registradas: $number' : 'Sets logged: $number';
  String difference(int change, String unit) {
    if (change == 0) return zero;
    return portuguese
        ? "Você levantou ${change.abs()} $unit a ${change > 0 ? 'mais' : 'menos'} que na sessão anterior."
        : "You lifted ${change.abs()} $unit ${change > 0 ? 'more' : 'less'} than in your previous session.";
  }
}

final class EnglishHevyCopy extends HevyCopy {
  const EnglishHevyCopy();
  @override
  bool get portuguese => false;
}

final class PortugueseHevyCopy extends HevyCopy {
  const PortugueseHevyCopy();
  @override
  bool get portuguese => true;
}
