import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definimos un ColorScheme rosa pastel
    final ColorScheme pastelScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFFFB7B2), // Un rosa salmón muy cute
      brightness: Brightness.light,
      // Personalizamos un poco más los tonos
      primary: const Color(0xFFFFB7B2),   // Rosita principal
      secondary: const Color(0xFFE8F0F5), // Azulito polar bien suave
      tertiary: const Color(0xFFFDE2E4),  // Rosa empolvado
    );

    return MaterialApp(
      title: 'Cake Calculator',
      theme: ThemeData(
        useMaterial3: true, // Estilo moderno
        colorScheme: pastelScheme,
        // Aplicamos la fuente bonita a todo el texto
        textTheme: GoogleFonts.poppinsTextTheme().apply(
          bodyColor: pastelScheme.onSurface,
          displayColor: pastelScheme.onSurface,
        ),
        // Estilo de los botones redondeados
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
            padding: const EdgeInsets.all(16.0),
          ),
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

// ============ AQUÍ COMIENZA LA CLASE CalculatorScreen ============

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0'; // Lo que ve el usuario
  String _currentOperation = ''; // Lo que vamos calculando internamente
  double _lastValue = 0.0; // Para la memoria simple (M+, M-)

  // Funciones de la calculadora
  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _display = '0';
        _currentOperation = '';
      } else if (value == 'M+') {
        // Guardar en memoria el valor actual
        _lastValue += double.tryParse(_display) ?? 0;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Guardado en memoria'),
            duration: Duration(milliseconds: 500),
          ),
        );
      } else if (value == 'MR') {
        // Recuperar memoria
        _display = _lastValue.toString();
      } else if (value == '=') {
        // Evaluar la operación
        _display = _evaluateExpression(_currentOperation + _display).toString();
        _currentOperation = '';
      } else if (value == 'EXP') {
        // Notación científica: convierte a 1eN
        _display = double.parse(_display).toStringAsExponential(2);
      } else if (['+', '-', 'x', '/'].contains(value)) {
        // Si presiona operador, guardamos la operacion y limpiamos
        _currentOperation = _display + value;
        _display = '0';
      } else {
        // Números y decimales
        if (_display == '0') {
          _display = value;
        } else {
          _display += value;
        }
      }
    });
  }

  double _evaluateExpression(String expression) {
    // Reemplazamos 'x' por '*'
    String expr = expression.replaceAll('x', '*');
    // Usamos RegExp para separar números y operadores
    List<String> parts = expr.split(RegExp(r'(?<=[0-9])(?=[+\-*/])|(?<=[+\-*/])(?=[0-9])'));
    if (parts.length != 3) return 0.0;

    double num1 = double.parse(parts[0]);
    double num2 = double.parse(parts[2]);
    String op = parts[1];

    switch (op) {
      case '+':
        return num1 + num2;
      case '-':
        return num1 - num2;
      case '*':
        return num1 * num2;
      case '/':
        return (num2 != 0) ? num1 / num2 : 0.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          // Pantalla de resultados
          Container(
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Text(
              _display,
              style: GoogleFonts.poppins(
                fontSize: 60,
                fontWeight: FontWeight.w300,
                color: colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Grid de botones
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.count(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  // Fila 1: Botones especiales
                  _buildButton('C', Colors.grey.shade300, Colors.black87),
                  _buildButton('M+', colorScheme.secondary, colorScheme.onSecondary),
                  _buildButton('MR', colorScheme.secondary, colorScheme.onSecondary),
                  _buildButton('÷', colorScheme.primary, colorScheme.onPrimary),
                  // Fila 2
                  _buildButton('7'),
                  _buildButton('8'),
                  _buildButton('9'),
                  _buildButton('x', colorScheme.primary, colorScheme.onPrimary),
                  // Fila 3
                  _buildButton('4'),
                  _buildButton('5'),
                  _buildButton('6'),
                  _buildButton('-', colorScheme.primary, colorScheme.onPrimary),
                  // Fila 4
                  _buildButton('1'),
                  _buildButton('2'),
                  _buildButton('3'),
                  _buildButton('+', colorScheme.primary, colorScheme.onPrimary),
                  // Fila 5
                  _buildButton('0'),
                  _buildButton('EXP', colorScheme.tertiary, colorScheme.onTertiary),
                  _buildButton('.'),
                  _buildButton('=', Colors.green.shade100, Colors.black87),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Método helper para construir botones con estilo consistente y pastel
  Widget _buildButton(String text, [Color? bgColor, Color? textColor]) {
    final theme = Theme.of(context);
    return ElevatedButton(
      onPressed: () => _onButtonPressed(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor ?? theme.colorScheme.surfaceContainerHighest,
        foregroundColor: textColor ?? theme.colorScheme.onSurface,
        elevation: 2,
        shadowColor: Colors.pink.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        textStyle: GoogleFonts.poppins(
          fontSize: 26,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Text(text),
    );
  }
}