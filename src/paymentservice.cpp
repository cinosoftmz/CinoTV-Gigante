#include "paymentservice.h"

PaymentService::PaymentService(QObject *parent)
    : QObject(parent)
{
}

bool PaymentService::demoMode() const
{
    return true;
}

QString PaymentService::status() const
{
    return m_status;
}

QString PaymentService::activePackage() const
{
    return m_activePackage;
}

bool PaymentService::enterAsGuest()
{
    m_status = QStringLiteral("Sessão de demonstração iniciada. Acesso gratuito ativo.");
    emit statusChanged();
    return true;
}

bool PaymentService::simulatePayment(const QString &packageId,
                                     const QString &packageName,
                                     int amountMeticais)
{
    Q_UNUSED(packageId)
    Q_UNUSED(amountMeticais)
    // Demonstração intencional: não há cobrança, gateway nem transação bancária.
    m_activePackage = packageName + QStringLiteral(" (DEMO FREE)");
    m_status = QStringLiteral("Demonstração: pacote ") + packageName
        + QStringLiteral(" ativado gratuitamente. Nenhum pagamento foi realizado.");
    emit activePackageChanged();
    emit statusChanged();
    return true;
}
