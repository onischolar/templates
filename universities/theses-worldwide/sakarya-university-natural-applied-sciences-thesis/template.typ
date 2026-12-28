#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let pv(k)=if named{g(k)}else{""}
  let person=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let author=if has(pv("cover_author")){pv("cover_author")}else{person}
  let doctor=g("degree",d:"master")=="doctor"
  let degree=l(if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]},if doctor{[PhD THESIS]}else{[MSc THESIS]})
  let bound=g("export_mode",d:"electronic")=="bound"
  let dep=g("department")
  let prog=g("program")
  let advisor=pv("advisor")
  let co=pv("coadvisor")
  let up(x)=if tr{upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let lead=8.7pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let major()={next();metadata("sakarya-recto");pagebreak(to:"odd",weak:true)}
  let foot(n)=context align(center,strong(counter(page).display(n)))
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,l("(Devamı)","(Continued)"),l("(Devamı)","(Continued)")),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",binding:left,margin:(inside:40mm,outside:25mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let front(t,outlined:true,centered:false,recto:true)={
    if recto{major()}
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:18pt)
    show heading.where(level:1):it=>align(if centered{center}else{left},it.body)
    v(25mm);heading(level:1,numbering:none,outlined:outlined,t)
  }
  let cover(inner)={
    set page(margin:(x:if inner{32.5mm}else{25mm},top:30mm,bottom:25mm))
    let row(height,c)=block(width:100%,height:height,align(center,c))
    row(60mm,l([T.C. \ SAKARYA ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ],[T.R. \ SAKARYA UNIVERSITY \ GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES]))
    row(60mm,text(size:if inner{12pt}else{14pt},top-edge:if inner{12pt}else{14pt},weight:"bold",up(meta.title)))
    row(10mm,degree)
    row(40mm,{author;if inner and has(pv("student_id")){parbreak();pv("student_id")}})
    row(10mm,if has(dep){l([#dep Anabilim Dalı],[#dep Department])})
    row(20mm,if has(prog){l([#prog Bilim Dalı],[#prog Program])})
    row(30mm,if inner{if has(advisor){[#l([Tez Danışmanı:],[Thesis Advisor:]) #advisor]};if has(co){parbreak();[#l([Ortak Danışman:],[Co-advisor:]) #co]}})
    align(center,if has(g("date")){up(g("date"))})
  }
  cover(false)
  pagebreak()
  // §3.5: outer reverse unnumbered.
  pagebreak()
  counter(page).update(1)
  cover(true)
  if not has(author) and not (has(s("body")) or has(s("abstract")) or has(s("abstract-tr")) or has(s("abstract-en")) or has(s("appendix")) or has(s("approval")) or has(s("declaration"))){return}
  pagebreak()
  // §3.5: inner reverse counted ii without folio.
  pagebreak()
  counter(page).update(3)
  set page(numbering:"i",footer:foot("i"),footer-descent:5.77mm)
  if named and (has(author) or has(s("approval"))){
    v(25mm)
    set par(justify:true,leading:single,spacing:6pt)
    l([#author tarafından hazırlanan “#meta.title” adlı tez çalışması #pv("defense_date") tarihinde aşağıdaki jüri tarafından #if has(pv("decision")){[#pv("decision") ile]} Sakarya Üniversitesi Fen Bilimleri Enstitüsü #dep Anabilim Dalı #if has(prog){[#prog Bilim Dalı’nda]} #degree olarak kabul edilmiştir.],[The thesis entitled “#meta.title” prepared by #author was accepted by the following jury on #pv("defense_date") as a #degree in Sakarya University Graduate School of Natural and Applied Sciences, #dep Department #if has(prog){[, #prog Program]}.])
    if has(s("approval")){parbreak();s("approval")}
    v(12mm)
    align(center,strong(l([Tez Jürisi],[Thesis Jury])))
    let sig(role,entry)=if has(entry) and bound{
      v(5mm)
      let bits=entry.split("|").map(str.trim)
      grid(columns:(27mm,1fr,35mm),column-gutter:3mm,align:left+top,role, {for (i,p) in bits.enumerate(){p;if i==0{parbreak()}}}, {v(9mm);line(length:35mm)})
    }
    sig(l([Jüri Başkanı:],[Head of Jury:]),pv("jury_chair"))
    sig(l([Jüri Üyesi:],[Jury Member:]),if has(advisor){advisor+" ("+l("Danışman","Advisor")+")"+" | "+pv("advisor_affiliation")}else{""})
    sig(l([Jüri Üyesi:],[Jury Member:]),if has(co){co+" ("+l("Ortak Danışman","Co-advisor")+")"+" | "+pv("coadvisor_affiliation")}else{""})
    for mem in pv("jury").split(";").map(str.trim).filter(has){sig(l([Jüri Üyesi:],[Jury Member:]),mem)}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front(l([ETİK İLKE VE KURALLARA UYGUNLUK BEYANNAMESİ],[STATEMENT OF COMPLIANCE WITH THE ETHICAL PRINCIPLES AND RULES]),outlined:false,recto:false)
    set par(justify:true,leading:single,spacing:6pt)
    l([Sakarya Üniversitesi Fen Bilimleri Enstitüsü Lisansüstü Eğitim-Öğretim Yönetmeliğine ve Yükseköğretim Kurumları Bilimsel Araştırma ve Yayın Etiği Yönergesine uygun olarak hazırlamış olduğum “#meta.title” başlıklı tezin bana ait, özgün bir çalışma olduğunu; çalışmamın tüm aşamalarında yukarıda belirtilen yönetmelik ve yönergeye uygun davrandığımı, tezin içerdiği yenilik ve sonuçları başka bir yerden almadığımı, tezde kullandığım eserleri usulüne göre kaynak olarak gösterdiğimi, bu tezi başka bir bilim kuruluna akademik amaç ve unvan almak amacıyla vermediğimi ve 20.04.2016 tarihli Resmi Gazete’de yayımlanan Lisansüstü Eğitim ve Öğretim Yönetmeliğinin 9/2 ve 22/2 maddeleri gereğince Sakarya Üniversitesi’nin abonesi olduğu intihal yazılım programı kullanılarak Enstitü tarafından belirlenmiş ölçütlere uygun rapor alındığını, #if has(pv("ethics_approval")){[etik kurul onay belgesi aldığımı (#pv("ethics_approval")), ]}çalışmamla ilgili yaptığım bu beyana aykırı bir durumun ortaya çıkması halinde doğabilecek her türlü hukuki sorumluluğu kabul ettiğimi beyan ederim.],[I declare that the thesis work titled “#meta.title”, which I have prepared in accordance with Sakarya University Graduate School of Natural and Applied Sciences regulations and Higher Education Institutions Scientific Research and Publication Ethics Directive, belongs to me, is an original work, I have acted in accordance with the regulations and directives mentioned above at all stages of my study, I did not get the innovations and results contained in the thesis from anywhere else, I duly cited the references for the works I used in my thesis, I did not submit this thesis to another scientific committee for academic purposes and to obtain a title, in accordance with articles 9/2 and 22/2 of the Graduate Education and Training Regulation published in the Official Gazette dated 20.04.2016, a report was received in accordance with criteria determined by the graduate school using the plagiarism software program to which Sakarya University is a subscriber, #if has(pv("ethics_approval")){[I have received an ethics committee approval document (#pv("ethics_approval")), ]}I accept all kinds of legal responsibility that may arise in case of a situation contrary to this statement.])
    if has(s("declaration")){parbreak();s("declaration")}
    v(12mm)
    align(right,{pv("defense_date");parbreak();if bound{v(12mm);l([İmza],[Signature]);parbreak()};author})
    next()
  }
  if named and has(s("dedication")){front(l([İTHAF],[DEDICATION]),outlined:false,recto:false);s("dedication");next()}
  if named and (has(s("preface")) or has(s("acknowledgements"))){front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]));s("preface");if has(s("acknowledgements")){parbreak();s("acknowledgements")};next()}
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]),outlined:false)
    align(right,strong(l([Sayfa],[Page])))
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:4,indent:5mm)
    next()
  }
  if has(s("abbreviations")){front(l([KISALTMALAR],[ABBREVIATIONS]));s("abbreviations");next()}
  if has(s("symbols")){front(l([SİMGELER],[SYMBOLS]));s("symbols");next()}
  let listing(t,target)=context if query(target).len()>0{front(t);align(right,strong(l([Sayfa],[Page])));outline(title:none,target:target);next()}
  listing(l([TABLO LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([ŞEKİL LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let main=s("abstract")
  let ta=if tr{combine(main,s("abstract-tr"))}else{s("abstract-tr")}
  let ea=if tr{s("abstract-en")}else{combine(main,s("abstract-en"))}
  let abst(c,turk)=if has(c){
    major()
    let ti=if turk==tr{meta.title}else{g("title_other")}
    v(25mm)
    if has(ti){align(center,strong(if turk{upper(ti.replace("i","İ").replace("ı","I"))}else{upper(ti)}));v(18pt)}
    show heading:set block(width:100%,sticky:true,above:0pt,below:18pt)
    show heading.where(level:1):it=>align(center,strong(it.body))
    heading(numbering:none,if turk{[ÖZET]}else{[SUMMARY]})
    set par(justify:true,leading:single,spacing:6pt)
    c
    let k=if turk==tr{meta.keywords_list.join(", ")}else{g("keywords_other")}
    if has(k){parbreak();v(6pt);[#strong(if turk{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  if tr{abst(ta,true);abst(ea,false)}else{abst(ea,false);abst(ta,true)}
  if has(s("body")) or has(s("introduction")){major()}
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"),footer-descent:5.77mm)
  set par(first-line-indent:0pt,leading:lead,spacing:12pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:12pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  show heading.where(level:1):it=>{
    major()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    v(25mm)
    context block(width:100%,sticky:true,above:0pt,below:18pt,[#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}])
  }
  show heading.where(level:3):set block(above:12pt,below:6pt)
  show heading.where(level:4):set block(above:12pt,below:6pt)
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,{
    let prefix=strong([#it.supplement #it.counter.display(it.numbering). ])
    align(center,grid(columns:(auto,auto),column-gutter:3pt,align:left+top,prefix,{set par(justify:true);[#it.body.]}))
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body");s("figures");s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇ VE ÖNERİLER],[CONCLUSIONS AND RECOMMENDATIONS]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    major();front(l([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:12pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:12pt,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    major();front(l([EKLER],[APPENDICES]))
    let heads=s("appendix").at("children",default:(s("appendix"),)).filter(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    for (i,h) in heads.enumerate(){[#l([Ek],[Appendix]) #numbering("A",i+1). #h.body];parbreak()}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      major()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      v(25mm)
      context [#l([Ek],[Appendix]) #counter(heading).display("A"). #it.body]
    }
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1.1",calc.max(counter(heading).get().first(),1),1,n))])
    s("appendix")
  }
  if named and has(s("ethics-decision")){major();front(l([ETİK KURUL ONAYI],[ETHICS COMMITTEE APPROVAL]));s("ethics-decision")}
  if named and has(s("publications")){major();front(l([YAYINLAR],[PUBLICATIONS]));s("publications")}
  if named and has(s("vita")){major();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
