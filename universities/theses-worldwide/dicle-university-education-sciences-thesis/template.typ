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
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=g("degree",d:"master")=="doctor"
  let deg=if phd{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let degree=l(deg,if phd{[DOCTORAL THESIS]}else{[MASTER'S THESIS]})
  let adv=priv("advisor")
  let dep=g("department")
  let prog=g("program")
  let date=g("date")
  let local-title=if tr{meta.title}else{g("title_other")}
  let english-title=if tr{g("title_other")}else{meta.title}
  let turkish-dept=if tr{dep}else{g("department_other")}
  let turkish-program=if tr{prog}else{g("program_other")}
  let tr-up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let up(v)=if tr{tr-up(v)}else{upper(v)}
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  show: oni-academic-defaults.with(continued:(none,l("(devamı)","(continued)"),l("(devamı)","(continued)")))
  show: oni-figures
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),numbering:none)
  set par(leading:single,spacing:single,first-line-indent:0pt)
  align(center,{
    set text(weight:"bold",size:14pt,top-edge:14pt)
    l([T.C. \ DİCLE ÜNİVERSİTESİ \ EĞİTİM BİLİMLERİ ENSTİTÜSÜ],[REPUBLIC OF TÜRKİYE \ DICLE UNIVERSITY \ INSTITUTE OF EDUCATIONAL SCIENCES])
    if has(dep){parbreak();up(dep)}
    if has(prog){parbreak();up(prog)}
    v(1fr)
    up(meta.title)
    v(1fr)
    degree
    v(16mm)
    if has(author){text(size:12pt,top-edge:12pt,author)}
    v(1fr)
    text(size:12pt,top-edge:12pt,[DİYARBAKIR #date])
  })
  next()
  align(center,{
    set text(weight:"bold",size:14pt,top-edge:14pt)
    [T.C. \ DİCLE ÜNİVERSİTESİ \ EĞİTİM BİLİMLERİ ENSTİTÜSÜ]
    if has(turkish-dept){parbreak();tr-up(turkish-dept)}
    if has(turkish-program){parbreak();tr-up(turkish-program)}
    v(1fr)
    if has(local-title){tr-up(local-title)}
    v(1fr)
    if has(author){[HAZIRLAYAN];parbreak();text(size:12pt,top-edge:12pt,author)}
    v(1fr)
    if has(adv){[Tez Danışmanı];parbreak();text(size:12pt,top-edge:12pt,adv)}
    v(1fr)
    text(size:12pt,top-edge:12pt,[DİYARBAKIR #date])
  })
  next()
  let front(t,listed:true)={
    show heading:set text(weight:"bold",size:12pt)
    show heading:set block(width:100%,sticky:true,above:0pt,below:24pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,outlined:listed,t)
  }
  if named and (has(author) or has(s("approval"))){
    front([KABUL VE ONAY],listed:false)
    set par(leading:lead,spacing:lead+6pt,justify:true,first-line-indent:12.5mm)
    [#author tarafından hazırlanan “#local-title” başlıklı bu tez, #priv("defense_date") tarihinde yapılan savunma sınavı sonucunda jüri tarafından #if g("decision")=="majority"{[oy çokluğu]}else{[oy birliği]} ile kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    let members=(adv,)+priv("jury").split(";").map(str.trim)
    for j in members.filter(has){
      block(sticky:true,width:100%,{
        v(12mm)
        grid(columns:(1fr,35mm),align:(left,right),gutter:6pt,j,line(length:100%,stroke:.5pt))
      })
    }
    if has(priv("director")){v(12mm);align(right,[#priv("director") \ Enstitü Müdürü])}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front([BEYAN],listed:false)
    set par(leading:lead,spacing:lead+6pt,justify:true,first-line-indent:12.5mm)
    if has(s("declaration")){s("declaration")}else{
      [Bu tezde akademik ve bilimsel etik kurallara uyduğumu, yararlandığım bütün kaynakları gösterdiğimi ve çalışmamın özgün olduğunu beyan ederim.]
    }
    v(14mm)
    align(right,{line(length:40mm);parbreak();author;parbreak();priv("defense_date")})
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:none,number-align:top+right,header-ascent:20mm,header:context align(right,counter(page).display("i")))
  set par(first-line-indent:(amount:12.5mm,all:true),justify:true,leading:lead,spacing:lead+6pt)
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front(l([ÖNSÖZ],[PREFACE]))
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    v(24pt)
    align(right,author)
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]))
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    show outline.entry.where(level:1):set block(above:13.8pt,below:single)
    show outline.entry.where(level:1):e=>if e.element.func()==heading and e.element.numbering!=none{
      context {
        let n=counter(heading).at(e.element.location()).first()
        let prefix=if e.element.supplement==l([Ek],[Appendix]){[#l([EK-],[APPENDIX-])#n]}else{[#n.]}
        link(e.element.location(),block(width:100%,[#prefix #upper(e.element.body) #box(width:1fr,repeat[.]) #e.page()]))
      }
    }else{e}
    outline(title:none,depth:4,indent:10pt)
    next()
  }
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let abs(c,ist,k,t)=if has(c) or has(k){
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    if has(t){align(center,strong(t));v(14pt)}
    set text(lang:if ist{"tr"}else{"en"})
    c
    if has(k){parbreak();v(24pt);set par(first-line-indent:0pt);[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  let words=g("keywords_list",d:()).join(", ")
  abs(if tr{main}else{other},true,if tr{words}else{g("keywords_other")},local-title)
  abs(if tr{other}else{main},false,if tr{g("keywords_other")}else{words},english-title)
  let listing(t,target)=context if query(target).len()>0{front(t);set par(first-line-indent:0pt,leading:single,spacing:single);outline(title:none,target:target);next()}
  listing(l([TABLOLAR LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("abbreviations")){front(l([KISALTMALAR LİSTESİ],[LIST OF ABBREVIATIONS]));s("abbreviations");next()}
  counter(page).update(1)
  set page(numbering:"1",footer:none,header:context align(right,counter(page).display("1")))
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show heading.where(level:1):it=>{
    next()
    v(10mm)
    context align(center,[#if it.numbering!=none{counter(heading).display(it.numbering);h(4pt)}#upper(it.body)])
  }
  show heading.where(level:2):it=>context [#if it.numbering!=none{counter(heading).display(it.numbering);h(4pt)}#upper(it.body)]
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures");s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bib_manual")) or has(s("bibliography")){
    heading(level:1,l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:6pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    heading(level:1,l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{next();context [#l([EK-],[APPENDIX-])#counter(heading).display("1") #it.body]}
    s("appendix")
  }
  if named and has(s("vita")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
