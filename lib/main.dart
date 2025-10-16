import 'package:calculator/my_button.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkTheme = false;

  void toggleTheme() {
    setState(() {
      _isDarkTheme = !_isDarkTheme;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkTheme ? ThemeData.dark() : ThemeData.light(),
      home: HomeScreen(
        toggleTheme: toggleTheme,
        isDarkTheme: _isDarkTheme,
      ),
    );
  }
}

class Calculation {
  final String expression;
  final String result;
  final DateTime timestamp;

  Calculation({
    required this.expression,
    required this.result,
    required this.timestamp,
  });
}

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkTheme;

  const HomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDarkTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double num1 = 0;
  double num2 = 0;
  String operator = "";
  String input = "0";
  bool shouldResetInput = false;
  bool isCalculated = false;
  List<Calculation> calculationHistory = [];
  int? currentHistoryIndex;


  void showPreviousCalculation() {
    if (calculationHistory.isEmpty) return;

    setState(() {
      if (currentHistoryIndex == null) {
        currentHistoryIndex = 0;
      } else {
        currentHistoryIndex = (currentHistoryIndex! + 1) % calculationHistory.length;
      }

      if (currentHistoryIndex! < calculationHistory.length) {
        Calculation calc = calculationHistory[currentHistoryIndex!];
        input = calc.result;
        num1 = double.parse(calc.result);
        operator = "";
        shouldResetInput = true;
        isCalculated = true;
      }
    });
  }

  void handlePress(String value) {
    setState(() {
      if (value == "c") {
        // Clear everything
        clearCalculator();
      } else if (value == "R") {
        // Show previous calculation from history
        showPreviousCalculation();
      } else if (value == "%") {
        // Percentage
        calculatePercentage();
      } else if (value == "+" || value == "-" || value == "*" || value == "/") {
        // Operator pressed
        handleOperator(value);
      } else if (value == "=") {
        // Equals pressed
        handleEquals();
      } else if (value == ".") {
        // Decimal point
        handleDecimalPoint();
      } else {
        // Number pressed (0-9, 00)
        handleNumber(value);
      }

      // Clear history selection when new input is made
      if (value != "R" && currentHistoryIndex != null) {
        currentHistoryIndex = null;
      }

      // Update num2 if operator is set and we're not in reset mode
      if (operator.isNotEmpty && !shouldResetInput && value != "=" && !isCalculated) {
        num2 = double.parse(input);
      }
    });
  }

  void clearCalculator() {
    num2 = 0;
    num1 = 0;
    input = "0";
    operator = "";
    shouldResetInput = false;
    isCalculated = false;
    currentHistoryIndex = null;
  }

  void removeLastCharacter() {
    setState(() {
      if (input.length > 1) {
        input = input.substring(0, input.length - 1);
      } else {
        input = "0";
      }
    });
  }

  void calculatePercentage() {
    if (input != "0") {
      double currentValue = double.parse(input);

      if (operator.isEmpty) {
        // Standalone percentage: 10% = 0.1
        currentValue = currentValue / 100;
        input = _formatNumber(currentValue);
        num1 = currentValue;
      } else {
        // Percentage with operator: 500 - 10% = 500 - (500 * 10%) = 450
        double percentageValue = (num1 * currentValue) / 100;

        if (operator == "+") {
          num2 = num1 + percentageValue;
        } else if (operator == "-") {
          num2 = num1 - percentageValue;
        } else if (operator == "*") {
          num2 = num1 * percentageValue;
        } else if (operator == "/") {
          num2 = num1 / percentageValue;
        }

        input = _formatNumber(num2);
      }
    }
  }

  void handleOperator(String value) {
    if (isCalculated) {
      // If we just calculated, use the result as num1 for new operation
      num1 = double.parse(input);
      operator = value;
      shouldResetInput = true;
      isCalculated = false;
    } else if (operator.isEmpty) {
      num1 = double.parse(input);
      operator = value;
      shouldResetInput = true;
    } else {
      // If operator already exists, calculate first
      calculateResult();
      operator = value;
      shouldResetInput = true;
      isCalculated = false;
    }
  }

  void handleEquals() {
    if (operator.isNotEmpty && !isCalculated) {
      // Store original values BEFORE calculation
      double originalNum1 = num1;
      double originalNum2 = num2;
      String originalOperator = operator;

      calculateResult();

      // Add to history with ORIGINAL values, not the updated ones
      String displayOperator = getDisplayOperator(originalOperator);
      String expression = "${_formatNumber(originalNum1)} $displayOperator ${_formatNumber(originalNum2)}";

      calculationHistory.insert(0, Calculation(
        expression: expression,
        result: input, // This is the calculated result
        timestamp: DateTime.now(),
      ));

      // Keep only last 50 calculations
      if (calculationHistory.length > 50) {
        calculationHistory.removeLast();
      }

      // Now clear the operator
      operator = "";
      shouldResetInput = true;
      isCalculated = true;

    }
  }

  void handleDecimalPoint() {
    if (shouldResetInput) {
      input = "0.";
      shouldResetInput = false;
      isCalculated = false;
    } else if (!input.contains(".")) {
      input += ".";
      isCalculated = false;
    }
  }

  void handleNumber(String value) {
    if (shouldResetInput || input == "0" || isCalculated) {
      input = value;
      shouldResetInput = false;
      isCalculated = false;
    } else {
      // Handle "00" case
      if (value == "00") {
        if (input != "0") {
          input += "00";
        }
      } else {
        input += value;
      }
    }

    // Remove leading zeros
    if (input.startsWith("0") && !input.startsWith("0.") && input.length > 1) {
      input = input.replaceFirst("0", "");
    }
  }

  void calculateResult() {
    if (operator.isEmpty) return;

    num2 = double.parse(input);
    double result = 0;

    switch (operator) {
      case "+":
        result = num1 + num2;
        break;
      case "-":
        result = num1 - num2;
        break;
      case "*":
        result = num1 * num2;
        break;
      case "/":
        if (num2 != 0) {
          result = num1 / num2;
        } else {
          input = "Error";
          num1 = 0;
          num2 = 0;
          operator = "";
          shouldResetInput = false;
          isCalculated = false;
          return;
        }
        break;
    }

    // Update values
    num1 = result;
    input = _formatNumber(result);
  }

  void addToHistory() {
    // Ensure we have a valid calculation to add to history
    if (operator.isEmpty) {
      return;
    }

    String displayOperator = getDisplayOperator(operator);
    String num1Str = _formatNumber(num1);
    String num2Str = _formatNumber(num2);

    String expression = "$num1Str $displayOperator $num2Str";

    calculationHistory.insert(0, Calculation(
      expression: expression,
      result: input,
      timestamp: DateTime.now(),
    ));

    // Keep only last 50 calculations
    if (calculationHistory.length > 50) {
      calculationHistory.removeLast();
    }
  }

  void loadFromHistory(int index) {
    if (index < calculationHistory.length) {
      Calculation calc = calculationHistory[index];
      setState(() {
        input = calc.result;
        num1 = double.parse(calc.result);
        operator = "";
        shouldResetInput = true;
        isCalculated = true;
        currentHistoryIndex = index;
      });
    }
  }

  String _formatNumber(double number) {
    if (number == number.toInt()) {
      return number.toInt().toString();
    }

    // Handle very large numbers
    if (number > 999999999999) {
      return number.toStringAsExponential(6);
    }

    // Format to remove unnecessary decimal places
    String formatted = number.toString();
    if (formatted.contains('.') && formatted.endsWith('0')) {
      while (formatted.endsWith('0')) {
        formatted = formatted.substring(0, formatted.length - 1);
      }
      if (formatted.endsWith('.')) {
        formatted = formatted.substring(0, formatted.length - 1);
      }
    }

    return formatted;
  }

  String getDisplayOperator(String op) {
    switch (op) {
      case "+": return "+";
      case "-": return "-";
      case "*": return "×";
      case "/": return "÷";
      default: return "";
    }
  }

  String getDisplayExpression() {
    if (currentHistoryIndex != null && calculationHistory.isNotEmpty) {
      Calculation calc = calculationHistory[currentHistoryIndex!];
      return calc.expression;
    }

    if (operator.isEmpty) {
      return "";
    }

    String displayNum1 = _formatNumber(num1);
    String displayNum2 = shouldResetInput ? "" : _formatNumber(num2);

    return "$displayNum1${getDisplayOperator(operator)}$displayNum2";
  }

  void showHistoryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          
          backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Calculation History",
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, size: 24),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: calculationHistory.isEmpty
              ? SizedBox( height: 200, child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "No calculations yet",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),)
              : SizedBox(
            width: double.maxFinite,
            height: 200,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: calculationHistory.length,
              itemBuilder: (context, index) {
                Calculation calc = calculationHistory[index];
                return Card(
                  color: Theme.of(context).cardColor,
                  margin: EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(
                      calc.expression,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    subtitle: Text(
                      "= ${calc.result}",
                      style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    trailing: Text(
                      "${calc.timestamp.hour.toString().padLeft(2, '0')}:${calc.timestamp.minute.toString().padLeft(2, '0')}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    onTap: () {
                      loadFromHistory(index);
                      Navigator.of(context).pop();
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            if (calculationHistory.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    calculationHistory.clear();
                    currentHistoryIndex = null;
                  });
                  Navigator.of(context).pop();
                },
                child: Text(
                  "Clear History",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> buttons = [
      {"text": "C", "value": "c"}, {"text": "%", "value": "%"}, {"text": "R", "value": "R"}, {"text": "÷", "value": "/"},
      {"text": "7", "value": "7"}, {"text": "8", "value": "8"}, {"text": "9", "value": "9"}, {"text": "×", "value": "*"},
      {"text": "4", "value": "4"}, {"text": "5", "value": "5"}, {"text": "6", "value": "6"}, {"text": "-", "value": "-"},
      {"text": "1", "value": "1"}, {"text": "2", "value": "2"}, {"text": "3", "value": "3"}, {"text": "+", "value": "+"},
      {"text": "0", "value": "0"}, {"text": ".", "value": "."}, {"text": "00", "value": "00"}, {"text": "=", "value": "="}
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      getDisplayExpression(),
                      style: TextStyle(
                        fontSize: 24,
                        color: (Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black).withAlpha(178),
                      ),
                    ),
                  ),
                  SizedBox(height: 25),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 40),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          input,
                          style: TextStyle(
                            fontSize: 48,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
            SizedBox(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: widget.toggleTheme,
                            icon: Icon(
                              widget.isDarkTheme ? Icons.wb_sunny : Icons.nights_stay,
                              size: 25,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                          IconButton(
                            onPressed: showHistoryDialog,
                            icon: Icon(
                              Icons.history_outlined,
                              size: 25,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          removeLastCharacter();
                        },
                        icon: Icon(
                          Icons.backspace_outlined,
                          size: 20,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                )
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: Theme.of(context).dividerColor),
            ),
            Flexible(
              child: GridView.builder(
                padding: EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: buttons.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12
                ),
                itemBuilder: (context, index) {
                  bool isOperator = buttons[index]["text"] == "÷" ||
                      buttons[index]["text"] == "×" ||
                      buttons[index]["text"] == "-" ||
                      buttons[index]["text"] == "+" ||
                      buttons[index]["text"] == "=";

                  if (isOperator) {
                    if (buttons[index]["text"] == "=") {
                      return MyButton(
                        onclick: () {
                          handlePress(buttons[index]["value"].toString());
                        },
                        text: buttons[index]["text"],
                        color: Colors.white,
                        bgColor: Colors.green,
                      );
                    } else {
                      return MyButton(
                        onclick: () {
                          handlePress(buttons[index]["value"].toString());
                        },
                        text: buttons[index]["text"],
                        color: Colors.green,
                        bgColor: Colors.green.shade50,
                      );
                    }
                  } else if (buttons[index]["text"] == "C") {
                    return MyButton(
                      onclick: () {
                        handlePress(buttons[index]["value"].toString());
                      },
                      text: buttons[index]["text"],
                      color: Colors.redAccent,
                      bgColor: Colors.red.shade50,
                    );
                  } else if (buttons[index]["text"] == "R") {
                    return MyButton(
                      onclick: () {
                        handlePress(buttons[index]["value"].toString());
                      },
                      icon: Icon(Icons.arrow_back, size: 25,color: Colors.green,),
                      color: Colors.green,
                      bgColor: Colors.green.shade50,
                    );
                  } else if (buttons[index]["text"] == "%") {
                    return MyButton(
                      onclick: () {
                        handlePress(buttons[index]["value"].toString());
                      },
                      text: buttons[index]["text"],
                      color: Colors.green,
                      bgColor: Colors.green.shade50,
                    );
                  } else {
                    return MyButton(
                      onclick: () {
                        handlePress(buttons[index]["value"].toString());
                      },
                      text: buttons[index]["text"],
                    );
                  }
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}