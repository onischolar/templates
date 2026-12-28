#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let tr=meta.lang_code=="tr"
  let t(a,b)=if tr{a}else{b}
  show: oni-academic-defaults.with(continued:(none,t("(devamı)","(continued)"),t("(devamı)","(continued)")),repeat-caption:true)
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let p(k)=if named{g(k)}else{""}
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let hu(v)=if v.func()==text{up(v.text)}else{upper(v)}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=g("degree",d:"master")=="doctor"
  let deg=t(if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"},if phd{"Doctoral Thesis"}else{"Master’s Thesis"})
  let university=t("Bolu Abant İzzet Baysal Üniversitesi","Bolu Abant İzzet Baysal University")
  let institute=t("Lisansüstü Eğitim Enstitüsü","Institute of Graduate Studies")
  let app=t([Ek],[Appendix])
  let next()=pagebreak(weak:true)
  let fs=12pt
  let single=1.8pt
  let lead=8.7pt
  let advisor=p("advisor")
  let coadvisor=p("coadvisor")
  let jurors=p("jury").split(";").map(str.trim).filter(has)
  let line-if(v)=if has(v){v;parbreak()}
  let cover-dep=if has(g("department")){if tr{[#up(g("department")) ANA BİLİM DALI]}else{[DEPARTMENT OF #up(g("department"))]}}
  set document(title:meta.title,author:if named and has(author){(author,)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:30mm,y:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:fs,top-edge:fs,bottom-edge:0pt,fill:black,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  {
    set text(size:14pt,top-edge:14pt,weight:"bold")
    set par(leading:2.1pt,spacing:3pt,justify:false)
    align(center,{
      [T.C. \ #up(university) \ #up(institute)]
      if has(cover-dep){parbreak();cover-dep}
      v(8mm)
      image("assets/logo.jpg",width:39.7mm,alt:"Bolu Abant İzzet Baysal Üniversitesi")
      v(1fr)
      up(meta.title)
      v(1fr)
      [#up(deg)#if has(g("programme")){[, #up(g("programme"))]}]
      v(1fr)
      line-if(up(author))
      if has(advisor){line-if(t([TEZ DANIŞMANI],[THESIS SUPERVISOR]));line-if(advisor)}
      if has(coadvisor){line-if(t([İKİNCİ DANIŞMAN],[SECOND THESIS SUPERVISOR]));line-if(coadvisor)}
      v(1fr)
      [BOLU#if has(g("date")){[, #up(g("date"))]}]
    })
  }
  next()
  counter(page).update(2)
  set page(numbering:"i",number-align:bottom+center,footer-descent:25mm - 12.5mm - fs)
  let front(c,listed:true)={
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,h.body))
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and (has(author) or has(advisor) or has(s("approval"))){
    front(t([KABUL VE ONAY SAYFASI],[ACCEPTANCE AND APPROVAL PAGE]),listed:false)
    if tr{[#author tarafından hazırlanan “#strong(up(meta.title))” başlıklı tez, #g("department") Ana Bilim Dalı #g("programme") Programında #deg olarak jürimiz tarafından #if g("decision",d:"unanimous")=="majority"{[oy çokluğu]}else{[oy birliği]} ile kabul edilmiştir.]}
    else{[The thesis entitled “#strong(up(meta.title))”, prepared by #strong(author), has been approved by our jury with #g("decision",d:"unanimous") vote as a #deg in the Department of #g("department"), Program of #g("programme").]}
    if has(p("defense_date")){parbreak();p("defense_date")}
    if has(s("approval")){parbreak();s("approval")}
    v(5mm)
    let rows=()
    if has(advisor){rows.push((block(width:100%,{[#t([Danışman],[Supervisor]) \ #advisor \ #p("advisor_affiliation")];v(7mm)}),[]))}
    for j in jurors{rows.push((block(width:100%,{[#t([Üye],[Member]) \ #j];v(7mm)}),[]))}
    if rows.len()>0{
      table(columns:(1fr,45mm),align:left+top,inset:5pt,stroke:.5pt,
      table.header(strong(t([Jüri Üyeleri],[Jury Members])),strong(t([İmza],[Signature]))),..rows.flatten())
    }
    if has(p("director")){
      v(9mm)
      align(center,[#t([Lisansüstü Eğitim Enstitüsü Onayı],[Approval of the Institute of Graduate Studies]) \ #p("director") \ #t([Enstitü Müdürü],[Director, Institute of Graduate Studies])])
    }
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front(t([ETİK BEYAN],[ETHICAL STATEMENT]),listed:false)
    if has(s("declaration")){s("declaration")}else{
      t([Bu tezde sunulan bilgi ve belgeleri akademik ve etik ilkelere uygun olarak elde ettiğimi, kaynakları usulüne uygun olarak gösterdiğimi ve çalışmamın özgün olduğunu beyan ederim.],[I declare that the data, information and documents in this thesis were obtained in accordance with academic and ethical principles, that the sources are properly acknowledged, and that the work is original.])
    }
    v(18mm)
    align(right,author)
    next()
  }
  if named and has(s("preface")){
    front(t([ÖN SÖZ],[PREFACE]),listed:false)
    s("preface")
    parbreak()
    align(right,[#author \ #p("defense_date")])
    next()
  }
  let abstracts(c,local,title,keys)=if has(c){
    let is-tr=if local{tr}else{not tr}
    let lt(a,b)=if is-tr{a}else{b}
    let lu(v)=if is-tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
    let curr-deg=lt(if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"},if phd{"Doctoral Thesis"}else{"Master’s Thesis"})
    front(lt([ÖZET],[ABSTRACT]))
    align(center,{
      set text(weight:"bold")
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      if has(title){line-if(title)}
      line-if(if is-tr{upper(curr-deg.replace("i","İ").replace("ı","I"))}else{upper(curr-deg)})
      line-if(up(author))
      line-if(lt([BOLU ABANT İZZET BAYSAL ÜNİVERSİTESİ],[BOLU ABANT İZZET BAYSAL UNIVERSITY]))
      line-if(lt([LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ],[INSTITUTE OF GRADUATE STUDIES]))
      let dep=if local{g("department")}else{g("department_other")}
      let prog=if local{g("programme")}else{g("programme_other")}
      if has(dep){line-if(lt([#lu(dep) ANA BİLİM DALI],[DEPARTMENT OF #lu(dep)]))}
      if has(prog){line-if(lt([#lu(prog) PROGRAMI],[PROGRAM OF #lu(prog)]))}
      if has(advisor){line-if([(#lt([TEZ DANIŞMANI],[SUPERVISOR]): #advisor)])}
      if has(coadvisor){line-if([(#lt([İKİNCİ DANIŞMAN],[CO-SUPERVISOR]): #coadvisor)])}
      let date=if local{g("date")}else{g("date_other")}
      line-if([BOLU#if has(date){[, #date]}])
      if has(s("body")){context{
        let end=query(<bolu-front-end>).first()
        [#numbering("I",counter(page).at(end.location()).first() - 1) + #counter(page).final().first()]
      }}
    })
    v(16pt)
    set text(lang:if is-tr{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:single,spacing:single)
    c
    v(6pt)
    if has(keys){[#strong(lt([ANAHTAR KELİMELER:],[KEYWORDS:])) #keys]}
    next()
  }
  let primary=s("abstract")
  let explicit-local=s(if tr{"abstract-tr"}else{"abstract-en"})
  let abs-local=if has(primary) and has(explicit-local) and primary!=explicit-local{primary+parbreak()+explicit-local}else if has(primary){primary}else{explicit-local}
  let abs-other=s(if tr{"abstract-en"}else{"abstract-tr"})
  abstracts(abs-local,true,meta.title,meta.at("keywords_list",default:()).join(", "))
  abstracts(abs-other,false,g("title_other"),g("keywords_other"))
  if has(s("body")){
    front(t([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    align(right,t([Sayfa],[Page]))
    set par(first-line-indent:0pt,leading:single,spacing:3pt)
    show outline.entry:e=>if e.element.func()==heading and e.level==1 and e.element.numbering!=none{
      context link(e.element.location(),block(width:100%,grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:5pt,[#counter(heading).at(e.element.location()).first(). #hu(e.body()) #box(width:1fr,repeat[.])],e.page())))
    }else{e}
    outline(title:none)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    front(c)
    align(right,t([Sayfa],[Page]))
    set par(first-line-indent:0pt,leading:single,spacing:3pt)
    outline(title:none,target:target)
    next()
  }
  listing(t([ŞEKİL LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(t([TABLO LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("symbols")) or has(s("abbreviations")){front(t([KISALTMA VE SEMBOLLER LİSTESİ],[LIST OF ABBREVIATIONS AND SYMBOLS]));s("abbreviations");s("symbols");next()}
  if named and has(s("acknowledgements")){front(t([TEŞEKKÜR],[ACKNOWLEDGEMENT]));set par(leading:lead,spacing:lead);s("acknowledgements");next()}
  if named and has(s("dedication")){v(1fr);align(right,s("dedication"));v(1fr);next()}
  if has(s("body")){[#metadata(none)<bolu-front-end>]}
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center,footer-descent:25mm - 12.5mm - fs)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1",supplement:t([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:12pt,below:lead)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,below:12pt,align(center,context [#if h.numbering!=none{[#counter(heading).display("1"). ]}#hu(h.body)]))
  show heading.where(level:2):set block(inset:(left:12.5mm))
  show heading.where(level:3):set block(inset:(left:12.5mm))
  show heading.where(level:4):set block(inset:(left:12.5mm))
  show figure.where(kind:table):set figure(supplement:t([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Şekil],[Figure]))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(center,[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let chapters(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(x) = x in ([], [ ]) or x.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let marks = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if marks.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = marks
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }
  let emit-chapters(c)={
    for (i,(h,pre,rest)) in chapters(c).enumerate(){
      if h!=none{
        if i>0{next()}
        reset()
        pre.join()
        h
      }
      rest.join()
    }
  }
  if has(s("body")){emit-chapters(s("body"))}
  s("figures")
  s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(t([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:6pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    front(t([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:app,outlined:false)
    show heading.where(level:1):h=>block(width:100%,sticky:true,context text(size:12pt,top-edge:12pt,weight:"bold",[#t([EK],[APPENDIX]) #counter(heading).display(h.numbering). #h.body]))
    set figure(numbering:n=>[#t([EK-],[APPENDIX-])#counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(#t([EK-],[APPENDIX-])#counter(heading).get().first().#n)])
    show: oni-academic-defaults.with(continued:(none,none,none),repeat-caption:false)
    emit-chapters(s("appendix"))
  }
}
