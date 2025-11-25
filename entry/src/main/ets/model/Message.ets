export interface MessageItem {
  id?: number;
  senderId?: number;
  receiverId?: number;
  content?: string;
  read?: boolean;
  createdTime?: string;
  senderName?: string;
  receiverName?: string;
  senderAvatar?: string;
  receiverAvatar?: string;
}
