#pragma once

#include <QObject>
#include <QString>

// Camada de pagamentos preparada para integração futura.
// Nesta versão, funciona exclusivamente em modo DEMO FREE:
// não contacta bancos, não cobra e não cria transações reais.
class PaymentService final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool demoMode READ demoMode CONSTANT)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(QString activePackage READ activePackage NOTIFY activePackageChanged)

public:
    explicit PaymentService(QObject *parent = nullptr);

    bool demoMode() const;
    QString status() const;
    QString activePackage() const;

    Q_INVOKABLE bool enterAsGuest();
    Q_INVOKABLE bool simulatePayment(const QString &packageId,
                                     const QString &packageName,
                                     int amountMeticais);

signals:
    void statusChanged();
    void activePackageChanged();

private:
    QString m_status = QStringLiteral("Modo DEMO FREE ativo. Nenhum pagamento real será efetuado.");
    QString m_activePackage = QStringLiteral("Ultra (DEMO FREE)");
};
