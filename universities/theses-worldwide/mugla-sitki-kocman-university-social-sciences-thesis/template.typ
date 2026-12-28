#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let p(k)=if named{g(k)}else{""}
  let degree=g("degree",d:"master")
  let deg(t)=if t{if degree=="doctor"{[DOKTORA TEZİ]}else if degree=="art"{[SANATTA YETERLİK TEZİ]}else{[YÜKSEK LİSANS TEZİ]}}else{if degree=="doctor"{[DOCTORAL THESIS]}else if degree=="art"{[PROFICIENCY IN ART THESIS]}else{[MASTER’S THESIS]}}
  let university(t)=if t{[MUĞLA SITKI KOÇMAN ÜNİVERSİTESİ]}else{[MUĞLA SITKI KOÇMAN UNIVERSITY]}
  let institute(t)=if t{[SOSYAL BİLİMLER ENSTİTÜSÜ]}else{[INSTITUTE OF SOCIAL SCIENCES]}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let up(v,t:tr)=if t{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let hu(v)=if v.func()==text{up(v.text)}else{upper(v)}
  let author=if has(a) and a.split(" ").len()>1{let parts=a.split(" ");parts.slice(0,-1).join(" ")+" "+if has(p("author_surname")){p("author_surname")}else{upper(parts.last())}}else{a}
  let advisor=p("advisor")
  let coadvisor=p("coadvisor")
  let jury=p("jury").split(";").map(str.trim).filter(has)
  let dep(t)=if t{if tr{g("department")}else{g("department_tr")}}else{g("department")}
  let title(t)=if t==tr{meta.title}else{g("title_other")}
  let chapters=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU")
  let enchapters=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN")
  let next()=pagebreak(weak:true)
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let font=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,fill:black,hyphenate:false)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:14.7pt,justify:true)
  let cover(outer)={
    set text(weight:"bold")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      if outer{image("assets/logo.png",width:16.3mm,alt:"Muğla Sıtkı Koçman University emblem");v(5mm)}
      [T.C. \ #university(tr) \ #institute(tr)]
      if has(dep(tr)){parbreak();if tr{[#up(dep(tr)) ANABİLİM DALI]}else{[DEPARTMENT OF #up(dep(tr))]}}
      if has(g("programme")){parbreak();g("programme")}
      v(1fr)
      up(meta.title)
      v(1fr)
      deg(tr)
      v(1fr)
      author
      v(1fr)
      if has(advisor){l([DANIŞMAN],[SUPERVISOR]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
      v(1fr)
      [#g("year") – Muğla]
    })
    next()
  }
  cover(true)
  cover(false)
  let simple(c,listed:true)={
    show heading:set text(size:fs,top-edge:fs,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(width:100%,sticky:true,above:0pt,below:14.7pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let sign(n,tag)=if has(n){
    grid(columns:(1fr,42mm),column-gutter:5mm,align:left+bottom,
      block(width:100%,{[#tag: #n];v(6mm)}),
      block(width:100%,{line(length:100%,stroke:.5pt);v(2mm)}))
  }
  let approval(t,custom:false)={
    let x(a,b)=if t{a}else{b}
    set text(lang:if t{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      strong([T.C. \ #university(t) \ #institute(t)])
      if has(dep(t)){parbreak();strong(if t{[#up(dep(t),t:true) ANABİLİM DALI]}else{[DEPARTMENT OF #up(dep(t),t:false)]})}
      v(8mm)
      if has(title(t)){strong(up(title(t),t:t));parbreak()}
      x([Hazırlayan],[Prepared by])
      parbreak()
      author
      if has(p("student_id")){parbreak();p("student_id")}
      v(8mm)
      strong(x([Sosyal Bilimler Enstitüsünce],[Institute of Social Sciences]))
      parbreak()
      deg(t)
      parbreak()
      x([Diploması Verilmesi İçin Kabul Edilen Tez],[Thesis Accepted for the Award of the Degree])
    })
    v(8mm)
    if has(p("defense_date")){[#x([Tezin Sözlü Savunma Tarihi :],[Oral Defense Date:]) #p("defense_date")];parbreak()}
    if has(p("submission_date")){[#x([Tezin Enstitüye Verildiği Tarih :],[Institute Submission Date:]) #p("submission_date")];parbreak()}
    sign(advisor,x([Tez Danışmanı],[Thesis Supervisor]))
    sign(coadvisor,x([İkinci Danışman],[Co-supervisor]))
    for j in jury{sign(j,x([Jüri Üyesi],[Jury Member]))}
    if has(p("director")){sign(p("director"),x([Enstitü Müdürü],[Director of Institute]))}
    if custom and has(s("approval")){s("approval")}
    align(center,[#g("year") – Muğla])
    next()
  }
  let minutes(t,custom:false)={
    let x(a,b)=if t{a}else{b}
    set text(lang:if t{"tr"}else{"en"})
    simple(x([TUTANAK],[MINUTES]),listed:false)
    if t{
      [Sosyal Bilimler Enstitüsü’nün #p("committee_date") tarih ve #p("committee_no") sayılı Yönetim Kurulu kararı ile tez jürisi olarak atandığımız, #dep(t) Anabilim/Anasanat Dalı #deg(t) Programı öğrencisi #author adlı adayın “#title(t)” adlı tezi incelenmiş ve aday #p("defense_date") tarihinde saat #p("defense_time")’da tez savunma sınavına alınmıştır.]
      parbreak()
      [Muğla Sıtkı Koçman Üniversitesi Lisansüstü Eğitim-Öğretim Yönetmeliği’nin #p("regulation_article") maddesi doğrultusunda yapılan tez savunma sınavı sonucunda tezin kabul edilmesine #if g("decision",d:"unanimous")=="majority"{[oy çokluğu]}else{[oy birliği]} ile karar verilmiştir.]
    }else{
      [Pursuant to the decision of the Executive Board of the Institute of Social Sciences dated #p("committee_date"), no. #p("committee_no"), the jury examined the thesis “#title(t)” by #author in #dep(t), and the candidate underwent oral defense on #p("defense_date") at #p("defense_time").]
      parbreak()
      [Under Article #p("regulation_article") of the Graduate Education Regulations of Muğla Sıtkı Koçman University, the jury resolved to accept the thesis by #if g("decision",d:"unanimous")=="majority"{[a majority vote]}else{[unanimous vote]}.]
    }
    if custom and has(s("minutes")){parbreak();s("minutes")}
    v(10mm)
    let sigbox(n,tag)=align(center,{line(length:45mm,stroke:.5pt);parbreak();tag;parbreak();n})
    if has(advisor){sigbox(advisor,x([Tez Danışmanı],[Supervisor]))}
    for pair in jury.chunks(2){
      v(10mm)
      grid(columns:(1fr,1fr),align:center+horizon,..pair.map(j=>sigbox(j,x([Üye],[Member]))))
    }
    next()
  }
  let ticktable(c,labels,selected,other:[])={
    set text(font:("Calibri",)+latin-sans,size:10pt,top-edge:10pt,bottom-edge:-2pt)
    set par(first-line-indent:0pt,leading:.5pt,spacing:.5pt,justify:false)
    let selected=selected.split(",").map(str.trim).filter(has)
    let rows=labels.enumerate().map(((i,k))=>([#k#if i==labels.len() - 1 and has(other){[: #other]}],if str(i+1) in selected{[X]}else{[]}))
    table(columns:(1fr,12mm),align:(left+top,center+horizon),inset:(x:5pt,y:1.5pt),stroke:.5pt,table.header(strong(c),[]),..rows.flatten())
  }
  let ethics(t,custom:false)={
    let x(a,b)=if t{a}else{b}
    set text(lang:if t{"tr"}else{"en"},size:11pt,top-edge:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    simple(x([ETİK BEYAN METNİ],[ETHICAL DECLARATION]),listed:false)
    if t{[Kendi gerçekleştirdiğim araştırmanın bir sonucu olan ve Muğla Sıtkı Koçman Üniversitesi Sosyal Bilimler Enstitüsü Tez Yazım Kılavuzuna göre yazılan “#title(t)” başlıklı bu tezin planlanmasından yazımına kadar tüm süreçlerde etik ilkelere bağlı kaldığımı, tezime ilişkin bilgi ve belgeleri akademik ve bilimsel etik kurallar çerçevesinde elde ettiğimi, kullandığım verilerde herhangi bir tahrifat yapmadığımı, tezimde kullandığım tüm görsel ve yazılı materyallerin kaynağını gösterdiğimi, yararlandığım eserlerin tümünün kaynaklar bölümünde yer aldığını ve tezde yapay zekâ (YZ) araçlarının kullanımına dair açıklamaların aşağıda belirttiğim şekilde olduğunu beyan ederim.]}
    else{[I declare that my own research in the thesis “#title(t)” was prepared in accordance with the thesis guide of the Institute of Social Sciences, Muğla Sıtkı Koçman University; that I complied with academic and scientific ethics, did not falsify data, acknowledged all materials and included all sources in the bibliography, and that use of AI tools is declared below.]}
    parbreak()
    strong(x([YAPAY ZEKÂ (YZ) KULLANIMINA DAİR BEYANNAME],[DECLARATION OF ARTIFICIAL INTELLIGENCE (AI) USE]))
    parbreak()
    if g("ai_mode",d:"unset")=="none"{
      x([Bu tez çalışması kapsamında herhangi bir YZ aracı kullanmadığımı beyan ederim.],[I declare that I did not use any AI tools in this thesis.])
    }else if g("ai_mode",d:"unset")=="used"{
      x([Tezin bazı bölümlerini düzenlemek için aşağıdaki tabloda belirttiğim bölümlerde YZ aracı kullandığımı beyan ederim. Kullandığım YZ araçlarının isimleri, versiyonları, erişim tarihleri, çalışmanın hangi aşamasında kullanıldığı ve bağlantıları tezin “Yapay Zekâ (YZ) Kullanım Yöntemi” başlığıyla Yöntem kısmında verilmiştir. Ayrıca tezde aşağıda beyan ettiğim bölümlerde YZ kullanımı uygun atıf ve kaynak gösterimi ile de belirtilmiştir.],[I declare that AI tools were used in the parts listed below. Tool names, versions, access dates, stages of use and links are given in the Methods under the section on AI use.])
      parbreak()
      let labels=if t{("Tezin özet bölümünün gözden geçirilmesinde kullanılmıştır.","Literatür taraması ve ilgili kaynakların bulunmasında kullanılmıştır.","Araştırma hipotezi /hipotezlerin belirlenmesinde kullanılmıştır.","Örneklem büyüklüğü tespiti/güç̧ analizi hesaplamasında kullanılmıştır.","Veri toplamada kullanılmıştır.","Veri depolamada kullanılmıştır.","Verilerin istatistiksel analizi, görselleştirilmesi veya yorumlanmasında kullanılmıştır.","Kaynakların istenen formata uygun olarak düzenlenmesinde ve doğrulanmasında kullanılmıştır.","Dilbilgisi ve yazım kontrolünde kullanılmıştır.","Akademik metinlerin çevirisi veya yabancı dilde ifadelerin kontrolü için kullanılmıştır.","Tez başlığının belirlenmesi veya şekillendirilmesinde kullanılmıştır.","Araştırma sorularının belirlenmesi veya optimize edilmesinde kullanılmıştır.","Tablo, şekil veya grafik oluşturulmasında kullanılmıştır.","İntihal ve benzerlik oranlarının kontrol edilmesinde kullanılmıştır.","Anket veya mülakat sorularının oluşturulmasında kullanılmıştır.","Sanat ve tasarım uygulama/üretim süreçlerinde kullanılmıştır.","Diğer kullanımlar (açıklayınız)")}else{("Review of abstract","Literature search and finding resources","Research hypothesis formulation","Sample size/power analysis","Data collection","Data storage","Statistical analysis, visualization or interpretation","Reference formatting and verification","Grammar and spelling","Translation or checking foreign-language expressions","Thesis title","Research questions","Table, figure or graphic creation","Plagiarism/similarity checking","Questionnaire or interview questions","Art and design production","Other use")}
      ticktable(x([YZ KULLANIMINA DAİR BEYANNAME],[AI USE DECLARATION]),labels,p("ai_uses"),other:p("ai_other"))
    }
    if custom and has(s("declaration")){parbreak();s("declaration")}
    v(10mm)
    align(right,{line(length:45mm,stroke:.5pt);parbreak();p("submission_date");parbreak();author})
    next()
  }
  let social(t,custom:false)={
    let x(a,b)=if t{a}else{b}
    set text(lang:if t{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    simple(x([BEYAN METNİ],[DECLARATION]),listed:false)
    align(center,strong(x([(Toplumsal Katkı / Sürdürülebilir Kalkınma)],[(Social Contribution / Sustainable Development)])))
    parbreak()
    x([Yüksek lisans/doktora tezi olarak sunduğum “#title(t)” başlıklı çalışmanın kapsamında yer alan Toplumsal Katkı ve Sürdürülebilir Kalkınma Temel Amaçları aşağıdaki tablolarda yer alan ilgili kısımlar işaretlenerek gösterilmiştir.],[The social contributions and Sustainable Development Goals of my thesis “#title(t)” are indicated in the tables below.])
    parbreak()
    let social-labels=if t{("Toplumun Öncelikli İhtiyaçlarının Belirlenmesi ve Analizi","Topluma Katkı Sağlayan Bilimsel Araştırma ve Geliştirme Çalışmaları","Toplum İçin Eğitim, Bilgilendirme ve Farkındalık Çalışmaları","Toplumun Öncelikli Sorunlarına Yönelik Bilimsel ve Yenilikçi Çözümler","Toplum İçin Kamu, Özel Sektör ve Sivil Toplum Kuruluşları Gibi Paydaşlarla İş Birliği","Yerel, Ulusal ve Küresel Tarihi ve Kültürel Değerlere Katkı","Toplum Yararına Yürütülen Sosyal Sorumluluk ve Kültürel Etkinlikler","Sanat, Tasarım ve Kültüre Katkı","Diğer (açıklayınız)")}else{("Identification and analysis of community priorities","Research and development contributing to society","Community education and awareness","Scientific and innovative solutions to social priorities","Cooperation with public, private and civil society stakeholders","Contribution to local, national and global historical and cultural values","Social responsibility and cultural events","Contribution to art, design and culture","Other")}
    ticktable(x([TOPLUMSAL KATKI],[SOCIAL CONTRIBUTION]),social-labels,p("social_uses"),other:p("social_other"))
    parbreak()
    let goals=if t{("Amaç 1: Yoksulluğa Son","Amaç 2: Açlığa Son","Amaç 3: Sağlık ve Kaliteli Yaşam","Amaç 4: Nitelikli Eğitim","Amaç 5: Toplumsal Cinsiyet Eşitliği","Amaç 6: Temiz Su ve Sanitasyon","Amaç 7: Erişilebilir ve Temiz Enerji","Amaç 8: İnsana Yakışır İş ve Ekonomik Büyüme","Amaç 9: Sanayi, Yenilikçilik ve altyapı","Amaç 10: Eşitsizliklerin Azaltılması","Amaç 11: Sürdürülebilir Şehirler ve Topluluklar","Amaç 12: Sorumlu Üretim ve Tüketim","Amaç 13: İklim Eylemi","Amaç 14: Sudaki Yaşam","Amaç 15: Karasal Yaşam","Amaç 16: Barış, Adalet ve Güçlü Kurumlar","Amaç 17: Amaçlar İçin Ortaklıklar","Diğer (açıklayınız)")}else{("No poverty","Zero hunger","Good health and well-being","Quality education","Gender equality","Clean water and sanitation","Affordable and clean energy","Decent work and economic growth","Industry, innovation and infrastructure","Reduced inequalities","Sustainable cities and communities","Responsible consumption and production","Climate action","Life below water","Life on land","Peace, justice and strong institutions","Partnerships for the goals","Other")}
    ticktable(x([SÜRDÜRÜLEBİLİR KALKINMA TEMEL AMAÇLARI],[SUSTAINABLE DEVELOPMENT GOALS]),goals,p("sdg_uses"),other:p("sdg_other"))
    if custom and has(s("social-declaration")){parbreak();s("social-declaration")}
    v(10mm)
    align(right,{line(length:45mm,stroke:.5pt);parbreak();p("submission_date");parbreak();author})
    next()
  }
  if named and (has(a) or has(advisor) or has(s("approval"))){
    approval(tr,custom:true)
    if not tr{approval(true)}
  }
  if named and (has(p("committee_date")) or has(s("minutes"))){
    minutes(tr,custom:true)
    if not tr{minutes(true)}
  }
  if named and (g("ai_mode",d:"unset")!="unset" or has(s("declaration"))){
    ethics(tr,custom:true)
    if not tr{ethics(true)}
  }
  if named and (has(a) and has(s("body")) or has(p("social_uses")) or has(p("sdg_uses")) or has(s("social-declaration"))){
    social(tr,custom:true)
    if not tr{social(true)}
  }
  let primary=s("abstract")
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let local=if has(primary) and has(explicit) and primary!=explicit{primary+parbreak()+explicit}else if has(primary){primary}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let keys=g("keywords_list",d:()).join(", ")
  let abs(c,t,local)=if has(c){
    set text(lang:if t{"tr"}else{"en"})
    if has(title(t)){align(center,strong(title(t)));parbreak()}
    simple(if t{[ÖZET]}else{[ABSTRACT]},listed:false)
    c
    let k=if local{keys}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if t{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  if tr{abs(local,true,true);abs(other,false,false)}else{abs(other,true,false);abs(local,false,true)}
  counter(page).update(1)
  set page(numbering:"I",number-align:bottom+right)
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    simple(l([ÖN SÖZ],[PREFACE]))
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    next()
  }
  if has(s("body")){
    simple(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:e=>if e.element.func()==heading and e.level==1 and e.element.numbering!=none{
        context link(e.element.location(),block(width:100%,above:6pt,{
          let n=counter(heading).at(e.element.location()).first()
          if e.element.supplement==l([Ek],[Appendix]){[#l([Ek-],[Appendix-])#numbering("A",n) #e.element.body #box(width:1fr,repeat[.]) #e.page()]}
          else{
            strong(if tr{[#chapters.at(n - 1,default:str(n)) BÖLÜM]}else{[CHAPTER #enchapters.at(n - 1,default:str(n))]})
            parbreak()
            [#strong(hu(e.element.body)) #box(width:1fr,repeat[.]) #e.page()]
          }
        }))
      }else{e}
      outline(title:none,indent:5mm)
    }
    next()
  }
  let lists(c,target)=context if query(target).len()>0{
    simple(c)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    outline(title:none,target:target)
    next()
  }
  lists(l([TABLOLAR],[LIST OF TABLES]),figure.where(kind:table))
  lists(l([ŞEKİLLER],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("abbreviations")){simple(l([KISALTMALAR],[ABBREVIATIONS]));s("abbreviations");next()}
  if has(s("transcription")){simple(l([TRANSKRİPSİYON],[TRANSCRIPTION]));s("transcription");next()}
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+right)
  if has(s("introduction")){simple(l([GİRİŞ],[INTRODUCTION]));s("introduction");next()}
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:fs,top-edge:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:14.7pt)
  show heading.where(level:1):it=>{
    next()
    align(center,context {
      let n=counter(heading).get().first()
      if tr{[#chapters.at(n - 1,default:str(n)) BÖLÜM]}else{[CHAPTER #enchapters.at(n - 1,default:str(n))]}
      parbreak()
      hu(it.body)
    })
  }
  show heading.where(level:2):set block(inset:(left:12.5mm))
  show heading.where(level:3):set block(inset:(left:12.5mm))
  show heading.where(level:4):set block(inset:(left:12.5mm))
  show heading.where(level:5):set block(inset:(left:12.5mm))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show figure:set block(above:14.7pt,below:14.7pt)
  show figure.caption:set text(size:fs,top-edge:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set align(center)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show footnote.entry:set text(font:font,size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show quote.where(block:true):it=>block(width:100%,inset:(x:12.5mm),above:6pt,below:6pt,{
    set text(size:10pt,top-edge:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    it.body
    if it.attribution!=none{it.attribution}
  })
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  for el in s("body").at("children",default:(s("body"),)){
    if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
    el
  }
  s("figures")
  s("tables")
  if has(s("discussion")){next();simple(l([TARTIŞMA VE BULGULAR],[DISCUSSION AND FINDINGS]));s("discussion")}
  if has(s("conclusion")){next();simple(l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    simple(l([KAYNAKÇA],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:14.7pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    set page(header:context{
      let page=here().page()
      let hs=query(heading.where(level:1)).filter(h=>h.supplement==l([Ek],[Appendix]) and h.location().page() <= page)
      if hs.len()>0{
        let h=hs.last()
        if h.location().page() < page{
          show link:it=>it.body
          set text(font:font,size:12pt,top-edge:12pt)
          set par(first-line-indent:0pt,leading:single,spacing:single)
          align(left,[#l([Ek-],[Appendix-])#numbering("A",counter(heading).at(h.location()).first()) #l([(Devam)],[(Continued)]) #h.body])
        }
      }
    })
    simple(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>block(width:100%,sticky:true,context [#l([Ek-],[Appendix-])#counter(heading).display("A") #it.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let seen=false
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{if seen{next()};seen=true;reset()}
      el
    }
  }
  if has(s("index")){next();simple(l([DİZİN],[INDEX]));s("index")}
  if named and has(s("vita")){
    if g("export_part",d:"full")=="deposit"{parbreak();emph(l([Özgeçmiş tam nüsha dışa aktarımında yer alır.],[The curriculum vitae is included in the Full copy export.]))}
    else{next();set page(numbering:none);simple(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]),listed:false);s("vita")}
  }
}
