#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=g("degree",d:"master")=="doctor"
  let deg=l(if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"},if phd{"Doctoral Thesis"}else{"Master's Thesis"})
  let deposit=g("export_mode",d:"complete")=="deposit"
  let dep=g("department")
  let adv=priv("advisor")
  let coadv=priv("coadvisor")
  let date=(g("month"),g("year")).filter(has).join(" - ")
  let font=("Times New Roman",)+latin-serif
  let uppertr(x)=if tr{upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let next()=pagebreak(weak:true)
  let recto()=context {let pos=locate(<mersin-main-start>).page();pagebreak(weak:true,to:if calc.odd(pos){"odd"}else{"even"})}
  let lead=8pt
  let single=1.65pt
  show: oni-academic-defaults.with(continued:(none, "(devamı)", "(devamı)"),repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set page(paper:"a4",margin:25mm,numbering:none,background:image("assets/cover.svg",width:100%,height:100%,alt:""))
  set text(font:font,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let jurors=priv("jury").split(";").map(str.trim).filter(has)
  let cover()=align(center,{
    set par(leading:3pt,spacing:3pt)
    image("assets/logo.png",width:28mm,alt:"Mersin University emblem")
    v(1fr)
    text(size:16pt,top-edge:16pt,weight:"bold",uppertr(meta.title))
    v(10mm)
    text(size:14pt,top-edge:14pt,weight:"bold",uppertr(deg))
    v(8mm)
    if has(a){text(size:14pt,top-edge:14pt,weight:"bold",uppertr(a))}
    v(1fr)
    {
      set text(size:14pt,top-edge:14pt,weight:"bold")
      l([MERSİN ÜNİVERSİTESİ],[MERSIN UNIVERSITY])
      parbreak()
      l([FEN BİLİMLERİ ENSTİTÜSÜ],[INSTITUTE OF NATURAL AND APPLIED SCIENCES])
      if has(dep){parbreak();uppertr(dep);[ ];l([ANABİLİM DALI],[DEPARTMENT])}
      v(1fr)
      [MERSİN]
      if has(date){parbreak();uppertr(date)}
      v(7mm)
    }
  })
  cover()
  next()
  counter(page).update(1)
  set page(background:none,numbering:"i",footer:none)
  {
    show heading:it=>[]
    heading(level:1,numbering:none,outlined:true,l([İÇ KAPAK],[INNER COVER]))
  }
  align(center,{
    set text(size:14pt,top-edge:14pt,weight:"bold")
    set par(leading:3pt,spacing:3pt)
    v(10mm)
    text(size:16pt,top-edge:16pt,uppertr(meta.title))
    v(1fr)
    uppertr(deg)
    v(1fr)
    if has(a){uppertr(a);parbreak()}
    if has(priv("orcid")){[ORCID ID: #priv("orcid")];parbreak()}
    v(1fr)
    l([MERSİN ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ],[MERSIN UNIVERSITY \ INSTITUTE OF NATURAL AND APPLIED SCIENCES])
    if has(dep){v(5mm);uppertr(dep);parbreak();l([ANABİLİM DALI],[DEPARTMENT])}
    if named and (has(adv) or has(coadv) or jurors.len()>0){
      v(1fr)
      l([DANIŞMAN VE JÜRİ ÜYELERİ],[ADVISOR AND JURY MEMBERS])
      v(5mm)
      {
        set text(size:12pt,top-edge:12pt)
        if has(adv){[#l([DANIŞMAN:],[ADVISOR:]) #adv];parbreak()}
        if has(priv("advisor_orcid")){[(ORCID: #priv("advisor_orcid"))];parbreak()}
        if has(coadv){[#l(text("2. DANIŞMAN:"),[SECOND ADVISOR:]) #coadv];parbreak()}
        if has(priv("coadvisor_orcid")){[(ORCID: #priv("coadvisor_orcid"))];parbreak()}
        for j in jurors{[#l([JÜRİ ÜYESİ:],[JURY MEMBER:]) #j];parbreak()}
      }
    }
    v(1fr)
    [MERSİN]
    if has(date){parbreak();uppertr(date)}
  })
  next()
  set page(numbering:"i",footer:auto,number-align:bottom+right,footer-descent:50%)
  let front(t)={
    show heading:set text(size:11pt,top-edge:11pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:15pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(numbering:none,level:1,t)
  }
  let sig(n,i)=grid(columns:(1fr,40mm),align:left+bottom,column-gutter:5mm,block(width:100%,{n;v(10mm)}),line(length:100%,stroke:.5pt))
  if named and not deposit and (has(a) or has(s("approval"))){
    front(l([ONAY],[APPROVAL]))
    set par(leading:single,spacing:6pt,justify:true)
    [#a #if has(adv){[tarafından #adv danışmanlığında]}else{[tarafından]} hazırlanan “#meta.title” başlıklı çalışma aşağıda imzaları bulunan jüri üyeleri tarafından #priv("defense_date") tarihinde yapılan Tez Savunma Sınavı sonucunda #if g("vote")=="majority"{[oyçokluğu]}else{[oybirliği]} ile #deg olarak kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    if has(adv){sig(adv,0)}
    if has(coadv){sig(coadv,0)}
    for (i,j) in priv("jury").split(";").map(str.trim).filter(has).enumerate(){sig(j,i)}
    parbreak()
    [Jüri kararı, Fen Bilimleri Enstitüsü Yönetim Kurulu’nun aşağıdaki tarih ve sayılı kararıyla onaylanmıştır.]
    parbreak()
    [Tarih: ];v(4mm);[Sayı:]
    v(8mm)
    if has(priv("director")){align(right,[#priv("director") \ Enstitü Müdürü])}
    v(1fr)
    emph[Bu tezde kullanılan özgün bilgiler, şekil, tablo ve fotoğraflardan kaynak göstermeden alıntı yapmak 5846 sayılı Fikir ve Sanat Eserleri Kanunu hükümlerine tabidir.]
    next()
  }
  if named and not deposit and (has(a) or has(s("declaration"))){
    front([ETİK BEYAN])
    if has(s("declaration")){s("declaration")}else{
      [Mersin Üniversitesi Lisansüstü Eğitim-Öğretim Yönetmeliğinde belirtilen kurallara uygun olarak hazırladığım bu tez çalışmasında,]
      list([Tez içindeki bütün bilgi ve belgeleri akademik kurallar çerçevesinde elde ettiğimi,],[Görsel, işitsel ve yazılı tüm bilgi ve sonuçları bilimsel ahlâk kurallarına uygun olarak sunduğumu,],[Başkalarının eserlerinden yararlanılması durumunda ilgili eserlere bilimsel normlara uygun olarak atıfta bulunduğumu,],[Atıfta bulunduğum eserlerin tümünü kaynak olarak kullandığımı,],[Kullanılan verilerde herhangi bir tahrifat yapmadığımı,],[Bu tezin herhangi bir bölümünü başka bir tez çalışması olarak sunmadığımı,],[Tezin tüm telif haklarını Mersin Üniversitesi’ne devrettiğimi])
      [beyan ederim.]
      v(12pt)
      align(center,strong[ETHICAL DECLARATION])
      [I declare that this thesis has been prepared in accordance with Mersin University graduate regulations and that its sources are appropriately acknowledged, its data are accurate, and it has not been submitted for another degree.]
    }
    v(12mm)
    align(right,{priv("defense_date");v(10mm);line(length:40mm);parbreak();a})
    next()
  }
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let abs(c,local)=if has(c){
    let ist=if local{tr}else{not tr}
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if ist{"tr"}else{"en"})
    let title=if local{meta.title}else{g("title_other")}
    if has(title){align(center,strong(if ist{upper(title.replace("i","İ").replace("ı","I"))}else{upper(title)}));v(11pt)}
    set par(first-line-indent:(amount:12.5mm,all:true),leading:single,spacing:single,justify:true)
    c
    let k=if local{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    if has(adv){parbreak();[#strong(if ist{[Danışman:]}else{[Advisor:]}) #adv]}
    next()
  }
  if tr{abs(main,true);abs(other,false)}else{abs(other,false);abs(main,true)}
  if named and (has(s("acknowledgements")) or has(priv("funding")) or has(priv("ethics_approval"))){
    front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]))
    s("acknowledgements")
    if has(priv("funding")){parbreak();priv("funding")}
    if has(priv("ethics_approval")){parbreak();priv("ethics_approval")}
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    outline(title:none,depth:4,indent:10mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{
    front(t);outline(title:none,target:target);next()
  }
  listing(l([TABLOLAR DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("abbreviations")){front(l([SİMGELER VE KISALTMALAR],[SYMBOLS AND ABBREVIATIONS]));s("abbreviations");next()}
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+right,header:if has(s("body")){block(width:100%,{
    set text(size:9pt,top-edge:9pt)
    if has(a){a;[, ]}
    [#deg, Fen Bilimleri Enstitüsü, Mersin Üniversitesi]
    if has(g("year")){[, #g("year")]}
    line(length:100%,stroke:.5pt)
  })}else{none})
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  [#metadata(none)<mersin-main-start>]
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(weight:"bold",size:11pt,top-edge:11pt)
  show heading:set block(width:100%,sticky:true,above:19pt,below:19pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):it=>{
    recto()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#counter(heading).display(it.numbering) #if it.body.func()==text{uppertr(it.body.text)}else{upper(it.body)}]
  }
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:19pt,below:19pt)
  show figure.caption:set text(size:11pt,top-edge:11pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:11pt,top-edge:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set footnote(numbering:page-footnotes("*"))
  show footnote.entry:set text(size:10pt,top-edge:10pt,style:"italic")
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇLAR VE ÖNERİLER],[CONCLUSIONS AND RECOMMENDATIONS]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    recto()
    front(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:19pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    recto()
    front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([Ek],[Appendix]) #counter(heading).display("A"): #it.body]
    }
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and not deposit and has(s("vita")){recto();front([ÖZGEÇMİŞ]);s("vita")}
  next()
  set page(numbering:none,header:none,background:image("assets/back.svg",width:100%,height:100%,alt:""))
  align(bottom+left,text(fill:white,size:8pt,weight:"bold",[MERSİN ÜNİVERSİTESİ]))
}
