import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/riley_controller.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_colors.dart';


class RileyChatbotPage extends StatelessWidget {
  RileyChatbotPage({Key? key}) : super(key: key);

  final RileyController controller = Get.put(RileyController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("AI Health Advisor"),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _showDisclaimerDialog(context),
              child: Icon(
                Icons.info_outline,
                color: AppColors.secondaryText,
                size: 20,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              // Chat messages list
              Expanded(
                child: Obx(
                      () => ListView.builder(
                    controller: controller.scrollController,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.getResponsiveSize(context, 14, 16, 16),
                      vertical: Responsive.getResponsiveSize(context, 16, 20, 20),
                    ),
                    itemCount: controller.messages.length + (controller.isLoading.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show typing indicator
                      if (index == controller.messages.length && controller.isLoading.value) {
                        return _buildTypingIndicator();
                      }

                      final message = controller.messages[index];
                      return _buildMessageBubble(context, message);
                    },
                  ),
                ),
              ),

              // Input bar
              _buildInputBar(context),
            ],
          ),
        ),
      ),
    );
  }

  // Message bubble widget
  Widget _buildMessageBubble(BuildContext context, ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: Responsive.getResponsiveSize(context, 12, 16, 16),
          left: message.isUser ? 60 : 0,
          right: message.isUser ? 0 : 60,
        ),
        child: Column(
          crossAxisAlignment: message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Message bubble
            GestureDetector(
              onLongPress: () => _showCopyOption(context, message.text),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: message.isUser ? AppColors.primaryText : AppColors.card,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                    bottomRight: Radius.circular(message.isUser ? 4 : 16),
                  ),
                ),
                child: message.isUser
                    ? Text(
                  message.text,
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: 15,
                    height: 1.4,
                  ),
                )
                    : MarkdownBody(
                  data: message.text,
                  onTapLink: (text, href, title) async {
                    if (href != null && href.isNotEmpty) {
                      final uri = Uri.parse(href);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    }
                  },
                  styleSheet: MarkdownStyleSheet(
                    a: const TextStyle(
                      color: Colors.blueAccent,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.blueAccent,
                    ),
                    p: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 15,
                      height: 1.4,
                    ),
                    h1: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    h2: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    h3: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    strong: const TextStyle(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                    em: const TextStyle(
                      color: AppColors.primaryText,
                      fontStyle: FontStyle.italic,
                    ),
                    listBullet: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 15,
                    ),
                    code: TextStyle(
                      backgroundColor: AppColors.background,
                      color: AppColors.accent,
                      fontFamily: 'monospace',
                    ),
                    codeblockDecoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Typing indicator
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 60),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Advisor is typing',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Input bar
  Widget _buildInputBar(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Responsive.getResponsiveSize(context, 16, 18, 18),
        vertical: Responsive.getResponsiveSize(context, 10, 12, 12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Text input field
          Expanded(
            child: TextField(
              controller: controller.textController,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Ask your advisor...',
                hintStyle: TextStyle(
                  color: AppColors.placeholderText,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: 10,
                ),
                isDense: true,
              ),
              maxLines: null,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty && !controller.isLoading.value) {
                  controller.sendMessage(value);
                }
              },
            ),
          ),
          const SizedBox(width: 10),

          // Send button
          Obx(
                () => GestureDetector(
              onTap: controller.isLoading.value
                  ? null
                  : () {
                final text = controller.textController.text;
                if (text.trim().isNotEmpty) {
                  controller.sendMessage(text);
                }
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: controller.isLoading.value
                      ? AppColors.secondaryText.withOpacity(0.5)
                      : AppColors.primaryText,
                  shape: BoxShape.circle,
                ),
                child: controller.isLoading.value
                    ? const CupertinoActivityIndicator(
                        color: AppColors.background,
                        radius: 10,
                      )
                    : const Icon(
                        CupertinoIcons.arrow_up,
                        color: AppColors.background,
                        size: 20,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }



  void _showDisclaimerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.secondaryText, size: 22),
            const SizedBox(width: 10),
            const Text(
              'Disclaimer',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'This app provides general fitness & nutrition information only.\n\n'
          'Not medical advice. Consult your doctor for health concerns.\n\n'
          'THAL.AI is not liable for health decisions.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryText,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Show copy option
  void _showCopyOption(BuildContext context, String text) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(CupertinoIcons.doc_on_clipboard, color: AppColors.primaryText),
              title: const Text(
                'Copy message',
                style: TextStyle(color: AppColors.primaryText, fontSize: 16),
              ),
              onTap: () {
                Clipboard.setData(ClipboardData(text: text));
                Get.back();
                Get.snackbar(
                  'Copied',
                  'Message copied to clipboard',
                  backgroundColor: AppColors.card,
                  colorText: AppColors.primaryText,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(16),
                  duration: const Duration(seconds: 2),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
