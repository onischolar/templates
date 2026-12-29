#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let en=meta.lang_code=="en"
  let tr(hr,en-text)=if en{en-text}else{hr}
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",default:"bachelor")
  let seminar=degree=="seminar"
  let master=degree=="master"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let author=if authors.len()>0{authors.first().name}else{""}
  let names=authors.map(a=>a.name)
  let kind=if seminar{[Seminarski rad]}else if master{[Diplomski rad]}else{[Završni rad]}
  let kind-en=if seminar{[Seminar paper]}else if master{[Graduate paper]}else{[Final paper]}
  let title-hr=if en{p("title_hr")}else{meta.title}
  let title-en=if en{meta.title}else{p("title_en")}
  let program-hr=if p("program_type",default:"university")=="professional"{[Stručni prijediplomski studij]}else if master{[Sveučilišni diplomski studij]}else{[Sveučilišni prijediplomski studij]}
  let program-en=if p("program_type",default:"university")=="professional"{[Professional Undergraduate Study Programme]}else if master{[University Graduate Study Programme]}else{[University Undergraduate Study Programme]}
  let lead=8.7pt
  let c(body)=block(width:100%,align(center,body))
  let next()=pagebreak(weak:true)
  let folio(fmt)=context align(right,counter(page).display(fmt))
  show: oni-academic-defaults.with(continued:(none,tr([Nastavak],[Continued]),tr([Nastavak],[Continued])))
  show: oni-figures.with(layout:q=>{
    if q.above{q.captions;q.words;q.body}else{q.body;q.captions}
    if q.note!=none{
      block(width:100%,above:4pt,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        align(center,q.note)
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:if seminar{names}else if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:tr("hr","en"),region:tr("HR","GB"),size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:29.4pt,justify:true)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  let cover(english:false,inner:false,seminar-cover:false)={
    set text(lang:if english{"en"}else{"hr"})
    set par(leading:lead,spacing:lead,justify:false)
    let pr=if english{program-en}else{program-hr}
    let detail=if english{p("program_en")}else{p("program")}
    set text(size:14pt)
    c(if english{[Josip Juraj Strossmayer University of Osijek]}else{[Sveučilište Josipa Jurja Strossmayera u Osijeku]})
    v(10pt)
    c(if english{[Faculty of Economics and Business in Osijek]}else{[Ekonomski fakultet u Osijeku]})
    v(10pt)
    c([#pr#if has(detail){[ #detail]}])
    v(if english{105pt}else{137pt})
    if not seminar-cover and has(author){c(author);v(14pt)}
    c(text(size:16pt,weight:"bold",upper(if english{title-en}else{title-hr})))
    v(36pt)
    c(text(size:12pt,if seminar-cover{[
      #if english{[Seminar paper for the course]}else{[Seminarski rad iz predmeta]} #p("course")
    ]}else if english{kind-en}else{kind}))
    set text(size:12pt)
    v(1fr)
    if inner and named{
      if has(p("course")){[#strong[Kolegij:] #p("course")];parbreak()}
      if has(p("student_id")){[JMBAG: #p("student_id")];parbreak()}
      if has(p("contact_email")){[e-mail: #p("contact_email")];parbreak()}
      if has(p("mentor")){v(15pt);[Mentor: #p("mentor")]}
      if has(p("co_mentor")){parbreak();[Komentor: #p("co_mentor")]}
      v(30pt)
    }
    if seminar-cover and named{
      let ids=p("student_id").split(regex("\s*;\s*"))
      let emails=p("contact_email").split(regex("\s*;\s*"))
      for (i,a) in authors.enumerate(){
        strong([#if english{[Student:]}else{[Student:]} #a.name])
        if has(ids.at(i,default:"")){parbreak();[JMBAG: #ids.at(i)]}
        let mail=a.at("email",default:emails.at(i,default:""))
        if has(mail){parbreak();[e-mail: #mail]}
        v(8pt)
      }
      if has(p("mentor")){align(right,[Mentor: #p("mentor")])}
      v(22pt)
    }
    c([Osijek#if has(p("year")){[, #p("year")]}])
    v(12pt)
  }
  if seminar{
    cover(english:en,seminar-cover:true)
  }else{
    cover(english:en)
    next()
    cover(english:en,inner:true)
    next()
    cover(english:not en)
  }
  next()
  counter(page).update(1)
  set page(numbering:"i",number-align:bottom+right,footer:folio("i"),footer-descent:18pt)
  if not seminar and named and has(author){
    {
      set text(lang:"hr")
      set par(leading:1.8pt,spacing:1.8pt,justify:true)
      c(text(size:14pt,weight:"bold",[IZJAVA]))
      v(6pt)
      c(text(size:14pt,weight:"bold",[
        O AKADEMSKOJ ČESTITOSTI, \
        PRAVU PRIJENOSA INTELEKTUALNOG VLASNIŠTVA, \
        SUGLASNOSTI ZA OBJAVU U INSTITUCIJSKIM REPOZITORIJIMA \
        I ISTOVJETNOSTI DIGITALNE I TISKANE VERZIJE RADA
      ]))
      v(24pt)
      if has(s("declaration")){s("declaration")}else{
        enum(
          [Kojom izjavljujem i svojim potpisom potvrđujem da je #lower(kind) isključivo rezultat osobnoga rada koji se temelji na vlastitim istraživanjima i oslanja se na objavljenu literaturu. Potvrđujem poštivanje nepovredivosti autorstva te točno citiranje radova drugih autora i referiranje na njih.],
          [Kojom izjavljujem da je Ekonomski fakultet u Osijeku, bez naknade u vremenski i teritorijalno neograničenom opsegu, nositelj svih prava intelektualnoga vlasništva u odnosu na navedeni rad pod licencom Creative Commons Imenovanje – Nekomercijalno – Dijeli pod istim uvjetima 3.0 Hrvatska.],
          [Kojom izjavljujem da sam suglasan/suglasna trajnom pohranjivanju i objavljivanju mog rada u Institucijskom digitalnom repozitoriju Ekonomskoga fakulteta u Osijeku, Repozitoriju Sveučilišta Josipa Jurja Strossmayera u Osijeku te javno dostupnom Repozitoriju Nacionalne i sveučilišne knjižnice u Zagrebu (u skladu s odredbama Zakona o visokom obrazovanju i znanstvenoj djelatnosti, NN 119/2022).],
          [Izjavljujem da sam autor/autorica predanog rada i da je sadržaj predane elektroničke datoteke u potpunosti istovjetan s dovršenom tiskanom verzijom rada predanom u svrhu obrane istog.]
        )
      }
      v(22pt)
      let fields=(("Ime i prezime studenta/studentice:",author),("JMBAG:",p("student_id")),("OIB:",p("personal_id")),("e-mail za kontakt:",p("contact_email")),("Naziv studija:",p("program")),("Naslov rada:",title-hr),("Mentor/mentorica rada:",p("mentor")))
      for (label,value) in fields{
        block(width:100%,below:6pt,[#label #value])
      }
      v(16pt)
      [U Osijeku, #p("signature_date") #if has(p("year")){[ #p("year")]} godine]
      v(12pt)
      align(right,block(width:55mm,align(center,{line(length:55mm,stroke:.5pt);parbreak();[Potpis]})))
    }
    next()
  }
  let summary(english:false,body,kw)=if has(body){
    {
      set text(lang:if english{"en"}else{"hr"})
      let ttl=if english{title-en}else{title-hr}
      if has(ttl){text(size:14pt,weight:"bold",ttl);parbreak();v(13pt)}
      block(sticky:true,below:lead,text(size:14pt,weight:"bold",if english{[ABSTRACT]}else{[SAŽETAK]}))
      body
      if kw.len()>0{
        v(lead)
        [#strong(if english{[Keywords:]}else{[Ključne riječi:]}) #kw.join(", ")]
      }
    }
    next()
  }
  let primary-abstract=(s("abstract"),s(if en{"abstract-en"}else{"abstract-hr"})).filter(has).join(parbreak())
  if seminar{
    summary(english:en,primary-abstract,meta.keywords_list)
  }else{
    summary(english:false,if en{s("abstract-hr")}else{primary-abstract},if en{p("keywords_hr").split(regex("\s*;\s*")).filter(x=>x!="")}else{meta.keywords_list})
    summary(english:true,if en{primary-abstract}else{s("abstract-en")},if en{meta.keywords_list}else{meta.keywords_en_list})
  }
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic")
  show heading:set block(sticky:true,above:lead+8pt,below:lead+8pt)
  let section(title,body,listed:true,break-page:false)={
    if break-page{next()}
    heading(level:1,numbering:none,outlined:listed,title)
    body
  }
  show figure.where(kind:table):set figure(supplement:tr([Tablica],[Table]),numbering:"1")
  show figure.where(kind:image):set figure(supplement:tr([Slika],[Figure]),numbering:"1")
  show figure.where(kind:"graph"):set figure(supplement:tr([Grafikon],[Chart]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:"graph"):set figure.caption(position:bottom)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,above:4pt,below:4pt,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,[#cap.supplement#if cap.numbering!=none{[ ];cap.counter.display(cap.numbering)}. #cap.body])
  })
  show figure:set block(above:lead,below:lead)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set table(stroke:.5pt,align:left+top)
  set math.equation(numbering:"(1)",supplement:tr([Jednadžba],[Equation]))
  show math.equation:set block(above:lead,below:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==none{link(it.target,e.body)}else{it}
  }
  context if query(heading.where(outlined:true)).len()>0{
    block(sticky:true,below:lead,text(size:16pt,weight:"bold",tr([SADRŽAJ],[CONTENTS])))
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>{
        let el=e.element
        if el.func()==heading{
          set text(size:if el.level==1{14pt}else{12pt},weight:if el.level<=2{"bold"}else{"regular"},style:if el.level==4{"italic"}else{"normal"})
          link(el.location(),e.indented(e.prefix(),[#e.body() #box(width:1fr,e.fill) #e.page()]))
        }else{e}
      }
      outline(title:none,depth:4,indent:12pt)
    }
    next()
  }
  context counter("efos-preliminary-pages").update(counter(page).get().first()-1)
  set page(numbering:"1",number-align:bottom+right,footer:folio("1"),footer-descent:18pt)
  counter(page).update(1)
  counter(heading).update(0)
  {
    set heading(numbering:"1.",supplement:tr([Poglavlje],[Chapter]))
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([Literatura],[References]),{
      if has(s("bib_manual")){s("bib_manual"); parbreak()}
    {
        let entries=slots.at("bib_entries",default:())
        if entries.len()>0{
          let numbered=if entries.any(e=>e.label!=none){entries}else{entries.sorted(key:e=>e.at("order",default:e.index)).enumerate().map(((i,e))=>{
            e.label=[#(i+1).]
            e
          })}
          oni-bib-default(mode:"hanging",entries:numbered,leading:lead,entry-spacing:lead,hanging-indent:0pt)
        }
      }
    },break-page:true)
  }
  context if has(s("appendix")) or (not seminar and (query(figure.where(kind:table,numbering:"1")).len()>0 or query(figure.where(kind:image,numbering:"1")).len()>0 or query(figure.where(kind:"graph",numbering:"1")).len()>0)){
    next()
    set page(numbering:"i",number-align:bottom+right,footer:folio("i"),footer-descent:18pt)
    context counter(page).update(counter("efos-preliminary-pages").get().first()+1)
    if not seminar and query(figure.where(kind:table,numbering:"1")).len()>0{
      section(tr([Popis tablica],[List of tables]),outline(title:none,target:figure.where(kind:table,numbering:"1")))
    }
    if not seminar and query(figure.where(kind:image,numbering:"1")).len()>0{
      section(tr([Popis slika],[List of figures]),outline(title:none,target:figure.where(kind:image,numbering:"1")),break-page:true)
    }
    if not seminar and query(figure.where(kind:"graph",numbering:"1")).len()>0{
      section(tr([Popis grafikona],[List of charts]),outline(title:none,target:figure.where(kind:"graph",numbering:"1")),break-page:true)
    }
    if has(s("appendix")){
      section(tr([Prilozi],[Appendices]),{
        set heading(numbering:"A",supplement:tr([Prilog],[Appendix]))
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let an(n)=[#numbering("A",counter(heading).get().first()).#n]
        show figure.where(kind:image):set figure(numbering:an)
        show figure.where(kind:table):set figure(numbering:an)
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        s("appendix")
      },break-page:true)
    }
  }
}
