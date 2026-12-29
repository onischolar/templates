#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let en=meta.lang_code=="en"
  let tr(a,b)=if en{b}else{a}
  let degree=get("degree",d:"master")
  let deg=(bachelor:[Bakalárska práca],master:[Diplomová práca],doctor:[Dizertačná práca]).at(degree)
  let deg-en=(bachelor:[Bachelor’s thesis],master:[Master’s thesis],doctor:[Doctoral thesis]).at(degree)
  let layout=get("layout",d:"general")
  let ft=layout=="technology"
  let fee=layout=="ecology"
  let school="Technická univerzita vo Zvolene"
  let faculty=get("faculty")
  let year=get("year")
  let city=get("city",d:"Zvolen")
  let lead=8.7pt
  let single=1.8pt
  let pitch=20.7pt
  let hf=if ft{latin-sans}else{latin-serif}
  let hs=if ft{17pt}else{16pt}
  show: oni-academic-defaults.with(continued:(none,tr([Pokračovanie],[Continued]),tr([Pokračovanie],[Continued])),repeat-caption:true,mark-first:true)
  show: oni-figures
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:tr("sk","en"),region:tr("SK","GB"),fill:black)
  set page(paper:"a4",margin:(left:35mm,right:20mm,y:25mm),numbering:none,header:none,footer:none)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  let ctext(c,size:12pt,weight:"regular")=block(width:100%,{
    set text(size:size,top-edge:size,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,leading:size*.725,spacing:size*.725,justify:false)
    align(center,c)
  })
  let cover-head()={
    ctext(if ft{upper(school)}else{school},size:if ft{16pt}else if fee{14pt}else{12pt},weight:"bold")
    if has(faculty){ctext(if ft{upper(faculty)}else{faculty},size:if ft{16pt}else if fee{14pt}else{12pt},weight:if ft{"bold"}else{"regular"})}
  }
  let title()={
    let size=if ft{16pt}else if fee{14pt}else{12pt}
    ctext(upper(meta.title),size:size,weight:"bold")
    if has(get("subtitle")){ctext(upper(get("subtitle")),size:size,weight:"bold")}
    ctext(deg,size:if ft{14pt}else if fee{14pt}else{12pt},weight:"bold")
  }
  let cover-foot(inner:false)={
    set text(weight:"bold")
    set par(justify:false)
    if fee{
      grid(columns:(1fr,1fr),align:(left+top,right+top),column-gutter:5mm,[#if inner{city;[ ]}#year],author)
    }else{
      if has(author){author;linebreak()}
      [#if inner{city;[ ]}#year]
    }
  }
  {
    set par(justify:false)
    if not ft and not fee{v(70pt)}
    cover-head()
    v(if ft or fee{28pt}else{55pt})
    if named and has(get("record_number")){get("record_number")}else{v(12pt)}
    v(if ft{140pt}else if fee{167pt}else{100pt})
    title()
    v(1fr)
    cover-foot()
    v(if ft{30pt}else if fee{6pt}else{55pt})
  }
  pagebreak()
  counter(page).update(1)
  {
    set par(justify:false)
    if not ft and not fee{v(70pt)}
    cover-head()
    v(if ft{192pt}else if fee{140pt}else{190pt})
    title()
    v(1fr)
    let values=(("Študijný program:",get("programme")),("Študijný odbor:",get("field")),("Školiace pracovisko:",get("department")),(if ft{"Vedúci záverečnej práce:"}else{"Školiteľ/Vedúci práce:"},private("supervisor")),("Konzultant:",private("consultant"))).filter(x=>has(x.last()))
    if values.len()>0{
      block(inset:(left:if ft{15mm}else{0mm}),grid(columns:(if fee{1fr}else{45mm},1fr),align:left+top,column-gutter:3mm,row-gutter:lead,..values.map(x=>(x.first(),x.last())).flatten()))
    }
    v(if ft{45pt}else{12pt})
    cover-foot(inner:true)
    v(if ft{30pt}else if fee{6pt}else{55pt})
  }
  pagebreak()
  set heading(numbering:"1.1.1",supplement:tr([Kapitola],[Chapter]))
  show heading:set text(font:hf,size:hs,top-edge:hs,bottom-edge:0pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:20pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  show heading.where(level:3):set text(size:12pt,top-edge:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,top-edge:12pt,style:"italic")
  let section(t,content,listed:true,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if content.has("children"){content.children}else{(content,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      content
    }
  }
  if named and has(s("assignment")){section([Zadanie záverečnej práce],s("assignment"),listed:false)}
  if named{
    pagebreak(weak:true)
    v(1fr)
    strong[BIBLIOGRAFICKÁ CITÁCIA]
    v(lead)
    if has(s("bibliographic-record")){s("bibliographic-record")}else{
      context {
        let n=if has(get("author_sort")){get("author_sort")}else{author}
        if has(n){[#n. ]}
        [#emph(meta.title) \[#deg\]. #school. ]
        if has(faculty){[#faculty. ]}
        if has(get("department")){[#get("department"). ]}
        [#city, ]
        if has(year){[#year, ]}
        [#counter(page).final().first() s.]
      }
    }
    v(30pt)
    if has(s("declaration")) or ft{
      pagebreak(weak:true)
      v(1fr)
      strong[Čestné vyhlásenie]
      v(lead)
      if has(s("declaration")){s("declaration")}else{[Potvrdzujem, že som túto záverečnú prácu vypracoval(a) samostatne a že všetky informačné zdroje sú riadne označené.]}
      v(30pt)
      grid(columns:(1fr,1fr),align:left+top,[Vo Zvolene, dňa #if has(get("place_date")){get("place_date")}else{[—]}],align(center,{line(length:50mm,stroke:.5pt);linebreak();[vlastnoručný podpis]}))
      v(35pt)
    }
    if has(s("acknowledgements")){
      pagebreak(weak:true)
      v(1fr)
      strong[Poďakovanie]
      v(lead)
      s("acknowledgements")
      v(35pt)
    }
  }
  let abst(body,english:false,words:"")=if has(body){
    section(if english{[Abstract]}else{[Abstrakt]},{
      set text(lang:if english{"en"}else{"sk"},region:if english{"GB"}else{"SK"})
      body
      if has(words){parbreak();[#strong(if english{[Key words:]}else{[Kľúčové slová:]}) #words]}
    },listed:false)
  }
  if en{
    abst(s("abstract-sk"),words:get("keywords_sk"))
    abst((s("abstract"),s("abstract-en")).filter(has).join([ ]),english:true,words:meta.keywords_list.join(", "))
  }else{
    abst((s("abstract"),s("abstract-sk")).filter(has).join([ ]),words:meta.keywords_list.join(", "))
    abst(s("abstract-en"),english:true,words:meta.keywords_en_list.join(", "))
  }
  pagebreak(weak:true)
  heading(numbering:none,outlined:false,tr([Obsah],[Contents]))
  {
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:3,indent:1.2em)
  }
  pagebreak(weak:true)
  set page(numbering:"1",footer:context block(width:100%,{
    set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
    line(length:100%,stroke:.4pt)
    align(center,counter(page).display("1"))
  }))
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tab.],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Obr.],[Fig.]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ ])
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:12pt,top-edge:12pt,bottom-edge:0pt,style:if fee{"normal"}else{"italic"},weight:if fee{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(if c.position==top and not fee{left}else{center},[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering) ]}#c.body])
    if c.position==top{v(4pt)}
  })
  set table(align:center+top,stroke:.5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([Rovnica],[Equation]))
  let list(t,target)=context if query(target).len()>0{
    section(t,{
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      outline(title:none,target:target)
    })
  }
  list(tr(if fee{[Zoznam ilustrácií]}else{[Zoznam obrázkov]},[List of figures]),figure.where(kind:image))
  list(tr([Zoznam tabuliek],[List of tables]),figure.where(kind:table))
  if has(s("abbreviations")) or has(s("symbols")){section(tr([Zoznam skratiek a značiek],[List of abbreviations and symbols]),{s("abbreviations");if has(s("abbreviations")) and has(s("symbols")){parbreak()};s("symbols")})}
  if has(s("glossary")){section(tr([Slovník termínov],[Glossary]),s("glossary"))}
  if has(s("errata")){section([Errata],s("errata"))}
  if has(s("introduction")){section(tr([Úvod],[Introduction]),s("introduction"),owned-heading:true)}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let groups(body)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let m=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if m.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=m
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  counter(heading).update(0)
  if has(s("body")){
    set par(first-line-indent:18pt)
    for (h,pre,b) in groups(s("body")){
      if h!=none{
        pagebreak(weak:true)
        if lower(plain(h.body)) in ("úvod","introduction","záver","conclusion","conclusions","conclusions and recommendations","záver a odporúčania","resumé","summary"){
          set heading(numbering:none)
          pre.join()
          h
          b.join()
        }else{pre.join();h;b.join()}
      }else{b.join()}
    }
  }
  if has(s("conclusion")){section(tr([Záver],[Conclusion]),s("conclusion"),owned-heading:true)}
  if has(s("summary-sk")){section([Resumé],s("summary-sk"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([Zoznam použitej literatúry],[References]),render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt))
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Prílohy],[Appendices]))
    {
      set par(justify:false,first-line-indent:0pt)
      outline(title:none,target:heading.where(level:1,numbering:"A.1"),depth:1)
    }
    {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Príloha],[Appendix]))
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:18pt,sticky:true,[#tr([Príloha],[Appendix]) #context counter(heading).display(h.numbering) #h.body])
      for (h,pre,b) in groups(s("appendix")){
        pagebreak(weak:true)
        pre.join()
        if h!=none{h}
        b.join()
      }
    }
  }
  if named and has(s("vita")){section(tr([Životopis autora],[Curriculum vitae]),s("vita"))}
}
