#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let up(v,local:tr)=if local{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let hu(v)=if v.func()==text{up(v.text)}else{upper(v)}
  let phd=g("degree",d:"master")=="doctor"
  let deg=l(if phd{[Doktora Tezi]}else{[Yüksek Lisans Tezi]},if phd{[Ph. D. Thesis]}else{[M. Sc. Thesis]})
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let surname=priv("author_surname")
  let author=if has(a) and has(surname){
    let c=a.split(" ")
    if c.len()>1{c.slice(0,-1).join(" ")+" "+surname}else{a}
  }else if has(a) and a.split(" ").len()>1{let c=a.split(" ");c.slice(0,-1).join(" ")+" "+upper(c.last())}else{a}
  let advisor=priv("advisor")
  let coadvisor=priv("coadvisor")
  let jurors=priv("jury").split(";").map(str.trim).filter(has)
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let font=("Times New Roman",)+latin-serif
  let dep=g("department")
  let dept=if has(dep){l([#dep Anabilim Dalında],[Department of #dep])}
  let next()=pagebreak(weak:true)
  let university=l([Karabük Üniversitesi],[Karabuk University])
  let institute=l([Lisansüstü Eğitim Enstitüsü],[Institute of Graduate Programs])
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:40mm,bottom:50mm),numbering:none)
  set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  {
    set text(font:("Arial",)+latin-sans,size:18pt,top-edge:18pt,weight:"bold",hyphenate:false)
    set par(leading:2.7pt,spacing:2.7pt,justify:false)
    align(center,{
      image("assets/logo.png",width:47.7mm,alt:"Karabük University emblem")
      v(8mm)
      up(meta.title)
      v(1fr)
      if has(g("year")){g("year");parbreak()}
      up(if tr{if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}}else{if phd{"Ph. D. Thesis"}else{"M. Sc. Thesis"}})
      if has(dep){parbreak();up(dep)}
      v(1fr)
      if has(author){author;parbreak()}
      v(10mm)
      if has(advisor){l([Tez Danışmanı],[Thesis Advisor]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
    })
  }
  next()
  set page(margin:(left:40mm,right:25mm,y:50mm),numbering:none)
  {
    set text(weight:"bold",hyphenate:false)
    set par(leading:lead,spacing:lead,justify:false)
    align(center,{
      up(meta.title)
      v(1fr)
      if has(author){author;parbreak()}
      if has(advisor){l([Tez Danışmanı],[Thesis Advisor]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
      v(1fr)
      [T.C. \ #university \ #institute]
      if has(dept){parbreak();dept}
      parbreak()
      if tr{[#deg \ Olarak Hazırlanmıştır]}else{[Prepared as \ #deg]}
      v(1fr)
      l([KARABÜK],[KARABUK])
      if has(g("date")){parbreak();g("date")}
    })
  }
  next()
  counter(page).update(1)
  set page(margin:(left:35mm,right:27mm,y:27mm),numbering:"1",number-align:bottom+center)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:14.7pt,justify:true)
  let front(c,top:2)={
    if top>0{v(top*20.7pt)}
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,c)
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]),top:5)
    {
      set par(first-line-indent:0pt,leading:3.9pt,spacing:8.9pt)
      show outline.entry:e=>if e.element.func()==heading and e.element.supplement==l([Ek],[Appendix]){
        context link(e.element.location(),block(width:100%,[#l([Ek],[Appendix]) #counter(heading).at(e.element.location()).first(): #e.element.body #box(width:1fr,repeat[.]) #e.page()]))
      }else{e}
      outline(title:none,depth:5,indent:5mm)
    }
    next()
  }
  let signature(n,label:[])=if has(n){
    grid(columns:(1fr,45mm),align:left+bottom,column-gutter:6mm,
      block(width:100%,{label;if has(label){[ ]};n;v(5mm)}),
      block(width:100%,{line(length:100%,stroke:.5pt);v(3mm)}))
  }
  if named and (has(a) or has(advisor) or has(s("approval"))){
    front(l([TEZ ONAY SAYFASI],[THESIS APPROVAL PAGE]),top:0)
    set par(first-line-indent:0pt,leading:3.9pt,spacing:8.9pt)
    if tr{[#author tarafından hazırlanan “#strong(up(meta.title))” başlıklı bu tezin #deg olarak uygun olduğunu onaylarım.]}
    else{[I certify that the thesis submitted by #author entitled “#strong(up(meta.title))” is adequate in scope and quality as a #deg.]}
    signature(advisor)
    if has(priv("advisor_department")){[#l([Tez Danışmanı],[Thesis Advisor]), #priv("advisor_department")]}
    signature(coadvisor)
    parbreak()
    if tr{[Bu çalışma, jürimiz tarafından #if g("decision",d:"unanimous")=="majority"{[oy çokluğu]}else{[oy birliği]} ile #dept #deg olarak kabul edilmiştir.]}
    else{[This thesis is accepted by the examining committee with #if g("decision",d:"unanimous")=="majority"{[a majority vote]}else{[a unanimous vote]} in #dept as a #deg.]}
    if has(priv("defense_date")){[ #priv("defense_date")]}
    if has(s("approval")){parbreak();s("approval")}
    if jurors.len()>0{
      grid(columns:(1fr,45mm),align:left+top,column-gutter:6mm,strong(l([Ünvanı, Adı SOYADI (Kurumu)],[Examining Committee Members (Institutions)])),strong(l([İmzası],[Signature])))
      for (i,j) in jurors.enumerate(){signature(j,label:if i==0{l([Başkan :],[Chairman:])}else{l([Üye :],[Member:])})}
    }
    parbreak()
    l([KBÜ Lisansüstü Eğitim Enstitüsü Yönetim Kurulu bu tez ile derecesini onamıştır.],[The Administrative Board of the Institute of Graduate Programs, Karabuk University, approves the degree awarded by this thesis.])
    signature(priv("director"))
    if has(priv("director")){l([Lisansüstü Eğitim Enstitüsü Müdürü],[Director of the Institute of Graduate Programs])}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front(l([DOĞRULUK BEYANI],[DECLARATION OF ACCURACY]))
    if has(s("declaration")){s("declaration")}else{
      l([Yüksek lisans/Doktora tezi olarak sunduğum bu çalışmayı bilimsel ahlak ve geleneklere aykırı herhangi bir yola tevessül etmeden yazdığımı, araştırmamı yaparken hangi tür alıntıların intihal kusuru sayılacağını bildiğimi, intihal kusuru sayılabilecek herhangi bir bölüme araştırmamda yer vermediğimi, yararlandığım eserlerin kaynakçada gösterilenlerden oluştuğunu ve bu eserlere metin içerisinde uygun şekilde atıf yapıldığını beyan ederim.],[I declare that I wrote this thesis in accordance with academic ethics, that it contains no plagiarism, and that all sources used in the work are duly cited and listed in the bibliography.])
      parbreak()
      l([Enstitü tarafından belli bir zamana bağlı olmaksızın, tezimle ilgili yaptığım bu beyana aykırı bir durumun saptanması durumunda, ortaya çıkacak ahlaki ve hukuki tüm sonuçlara katlanmayı kabul ederim.],[I accept the moral and legal consequences if any violation of this declaration is established by the Institute.])
    }
    v(10mm)
    signature(author,label:l([Adı Soyadı:],[Name:]))
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front(l([ÖNSÖZ],[PREFACE]))
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    next()
  }
  let keys=g("keywords_list",d:()).join("; ")
  let otherkeys=g("keywords_other").replace(",",";")
  let primary=s("abstract")
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let al=if has(primary) and has(explicit) and primary!=explicit{primary+parbreak()+explicit}else if has(primary){primary}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let abstracts(c,local)=if has(c){
    let ist=if local{tr}else{not tr}
    front(if ist{[ÖZ]}else{[ABSTRACT]})
    set text(lang:if ist{"tr"}else{"en"})
    c
    let k=if local{keys}else{otherkeys}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  if tr{abstracts(al,true);abstracts(other,false)}else{abstracts(other,false);abstracts(al,true)}
  let archive(ist)={
    let t(x,y)=if ist{x}else{y}
    front(t([ARŞİV KAYIT BİLGİLERİ],[ARCHIVE RECORD INFORMATION]))
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    let title=if ist==tr{meta.title}else{g("title_other")}
    let de=if ist==tr{dep}else{g("department_other")}
    let k=if ist==tr{keys}else{otherkeys}
    let rows=(
      (t([Tezin Adı],[Name of the Thesis]),title),
      (t([Tezin Yazarı],[Author of the Thesis]),author),
      (t([Tezin Danışmanı],[Advisor of the Thesis]),(advisor,coadvisor).filter(has).join("; ")),
      (t([Tezin Derecesi],[Status of the Thesis]),t(if phd{[Doktora]}else{[Yüksek Lisans]},if phd{[PhD]}else{[Master’s Degree]})),
      (t([Tezin Tarihi],[Date of the Thesis]),priv("defense_date")),
      (t([Tezin Alanı],[Field of the Thesis]),de),
      (t([Tezin Yeri],[Place of the Thesis]),t([KBÜ/LEE],[UNIKA/IGP])),
      (t([Tezin Sayfa Sayısı],[Total Page Number]),context [#counter(page).final().first()]),
      (t([Anahtar Kelimeler],[Keywords]),k),
    )
    table(columns:(38mm,1fr),align:left+top,inset:5pt,stroke:.5pt,..rows.map(row=>(strong(row.first()),row.last())).flatten())
    next()
  }
  if named and has(s("body")){archive(true);archive(false)}
  if has(s("abbreviations")){
    front(l([KISALTMALAR],[ABBREVIATIONS]))
    s("abbreviations")
    next()
  }
  let intro(k,t)=if has(s(k)){front(t,top:0);s(k);parbreak()}
  intro("research-topic",l([ARAŞTIRMANIN KONUSU],[SUBJECT OF THE RESEARCH]))
  intro("research-purpose",l([ARAŞTIRMANIN AMACI VE ÖNEMİ],[PURPOSE AND SIGNIFICANCE]))
  intro("research-method",l([ARAŞTIRMANIN YÖNTEMİ],[RESEARCH METHOD]))
  intro("research-hypotheses",l([ARAŞTIRMA HİPOTEZLERİ / PROBLEM],[RESEARCH HYPOTHESES / PROBLEM]))
  intro("research-sample",l([EVREN VE ÖRNEKLEM],[POPULATION AND SAMPLE]))
  intro("research-scope",l([KAPSAM VE SINIRLILIKLAR],[SCOPE AND LIMITATIONS]))
  intro("previous-studies",l([ÖNCEKİ ÇALIŞMALAR],[PREVIOUS STUDIES]))
  intro("introduction",l([GİRİŞ],[INTRODUCTION]))
  set heading(numbering:(..c)=>{let n=c.pos();if n.len()==5{numbering("1.1.1.1.a.",..n)}else{numbering("1.1.",..n)}},supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:1):it=>{
    next()
    align(center,context [#counter(heading).display(it.numbering) #hu(it.body)])
  }
  show heading.where(level:2):set text(size:13pt,top-edge:13pt)
  show heading.where(level:3):set text(size:13pt,top-edge:13pt)
  show heading.where(level:2):set block(inset:(left:5mm))
  show heading.where(level:3):set block(inset:(left:5mm))
  show heading.where(level:4):set block(inset:(left:5mm))
  show heading.where(level:5):set block(inset:(left:5mm))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:20.7pt,below:20.7pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,below:if it.kind==table{10pt}else{0pt},{
    let txt=[#strong[#it.supplement #it.counter.display(it.numbering):] #it.body]
    if measure(txt).width<=148mm{align(center,txt)}else{txt}
  })
  set table(align:left+top,inset:(x:1.5mm,y:4pt))
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show table.cell.where(y:0):set text(weight:"bold")
  show footnote.entry:set text(font:font,size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show quote.where(block:true):it=>block(width:100%,inset:(left:12.5mm,right:5mm),above:10pt,below:10pt,{
    set text(size:10pt,top-edge:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    it.body
    if it.attribution!=none{it.attribution}
  })
  set math.equation(numbering:"(1)")
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){next();front(l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(l([KAYNAKÇA],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.9pt,entry-spacing:13.9pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  let listing(c,target)=context if query(target).len()>0{
    next()
    front(c)
    set par(first-line-indent:0pt,leading:3.9pt,spacing:8.9pt)
    outline(title:none,target:target)
  }
  listing(l([TABLOLAR LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("appendix")){
    next()
    front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"1.1.",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>block(width:100%,sticky:true,context [#l([Ek],[Appendix]) #counter(heading).display("1"): #it.body])
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if named and has(s("vita")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
