#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  let semilight=("Segoe UI Semilight",)+latin-sans
  let semibold=("Segoe UI Semibold",)+latin-sans
  let running=if has(g("short_title")){g("short_title")}else{meta.title}
  let shorten(v,limit:70)={
    let result=()
    for word in str(v).split(" "){
      if (result+ (word,)).join(" ").len() <= limit {result.push(word)}else{break}
    }
    if result.len()==0{return [ ]}
    let value=result.join(" ")
    if value.len() < str(v).len(){value+"…"}else{value}
  }
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:170mm,height:240mm,margin:(top:15mm,bottom:15mm,x:22mm),
    header:context{
      let n=counter(page).get().first()
      if n>1 and mode in ("manuscript","complete"){
        set text(font:semilight,size:8pt)
        align(if calc.odd(n){right}else{left},block(width:100%,[
          #if named and people.len()>0{[#shorten(people.first().name,limit:25)#if people.len()>1{[ et al.] }:#h(2pt)]}#shorten(running,limit:if named{45}else{70})
          #linebreak()J. Geogr. Inst. Cvijic.
        ]))
      }
    },
    footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},text(font:semilight,size:8pt,str(n)))
    })
  set text(font:semilight,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:5mm,leading:1.5pt,spacing:1.5pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set block(width:100%,above:12pt,below:2pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,font:semilight,weight:"regular")
  show heading.where(level:1):set text(font:semibold,weight:"semibold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set list(indent:2.5mm,body-indent:2.5mm)
  set enum(indent:2.5mm,body-indent:2.5mm)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.caption:c=>block(width:100%,sticky:true,align(if c.kind==table{left}else{center},{
    set text(font:semilight,size:8pt)
    set par(first-line-indent:0pt,justify:false,leading:1.5pt)
    if c.numbering!=none{[#text(font:semibold,weight:"semibold")[#c.supplement #context c.counter.display(c.numbering).] ]}
    c.body
  }))
  show figure:set block(above:9pt,below:9pt)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:2pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(font:semilight,size:8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:8pt,font:semilight)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt,justify:false)
  set footnote.entry(indent:2mm)
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let table-body(body)={
    let entries=find-notes(body)
    counter("jovan-table-note").update(0)
    {
      show footnote:f=>{
        counter("jovan-table-note").step()
        context [#metadata(f.location())<jovan-table-note>#super(numbering("a",counter("jovan-table-note").get().first()))]
      }
      body
    }
    for (i,f) in entries.enumerate(){align(left,block(width:100%,above:3pt,text(size:8pt,[#super(numbering("a",i+1)) #f.body])))}
  }
  show footnote.entry:e=>context{if not query(<jovan-source-note>).any(m=>m.value==e.note.location()) and not query(<jovan-table-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(3pt,weak:true)}
      table-body(p.body)
      if not p.above{v(3pt,weak:true);p.captions}
      if p.note!=none{align(left,block(width:100%,above:3pt,text(size:8pt,p.note)))}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let sub(t,k)=if present(k){block(width:100%,above:9pt,below:2pt,sticky:true,text(font:semibold,weight:"semibold",t));s(k);parbreak()}
  let masthead()={
    set text(size:8pt,hyphenate:false)
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(16mm,1fr,12mm),column-gutter:3mm,align:(left+horizon,center+horizon,right+horizon),
      pdf.artifact(image("journal-emblem.png",width:16mm,alt:"Journal of the Geographical Institute emblem")),
      [www.gi.sanu.ac.rs, www.doiserbia.nb.rs#linebreak()J. Geogr. Inst. Cvijic.],
      pdf.artifact(image("cvijic-portrait.png",width:11.6mm,alt:"Portrait of Jovan Cvijić")))
    line(length:100%,stroke:.5pt)
    block(width:100%,above:9pt,[#emph(g("article_type",d:"Original scientific paper"))#h(1fr)#if has(g("udc")){[UDC: #g("udc")]}])
    v(20mm,weak:false)
  }
  let title()=if has(meta.title){block(width:100%,above:0pt,below:9pt,sticky:true,text(font:semibold,size:12pt,weight:"semibold",upper(meta.title)))}
  let identity()=if named and people.len()>0{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let ca=people.filter(a=>a.at("corresponding",default:false)).first(default:none)
    if ca==none{ca=people.filter(a=>has(a.at("email",default:""))).first(default:none)}
    let names=people.map(a=>[
      #emph(a.name)#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}
      #if ca!=none and a==ca and has(a.at("email",default:"")){footnote(numbering:n=>"*",[Corresponding author, e-mail: #a.email])}
    ])
    block(width:100%,below:9pt,names.join([, ]))
    for (i,u) in units.enumerate(){
      let emails=people.filter(a=>aff(a).contains(u)).map(a=>a.at("email",default:"")).filter(has).dedup()
      block(width:100%,text(size:8pt,[#super(str(i+1))#u#if emails.len()>0{[; e-mail: #emails.join(", ")]}]))
    }
    sub("Contact details","contact-details")
    sub("Present address","present-address")
  }
  let opening()={
    if present("abstract"){block(width:100%,above:9pt,text(size:8pt,{
      set par(first-line-indent:0pt,justify:true,leading:1.5pt)
      [#text(font:semibold,weight:"semibold")[Abstract:] #s("abstract")]
    }))}
    if meta.keywords_list.len()>0{block(width:100%,above:9pt,below:6pt,text(size:8pt,[#text(font:semibold,weight:"semibold")[Keywords:] #meta.keywords_list.join("; ")]))}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    block(width:100%,above:9pt,below:9pt,sticky:true,text(font:semibold,weight:"semibold")[References])
    set text(size:8pt)
    set par(justify:true,first-line-indent:0pt)
    if present("bibliography"){render-bib(s("bibliography"),size:8pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,[Appendix #letter. #h.body])
        if cuts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let all-body()={s("body");s("figures");s("tables");appendix()}
  let capture(body)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated}))<jovan-table>])
    }
    show figure.where(kind:image):none
    show table:t=>pdf.artifact([#metadata((n:none,body:t,title:none,note:none,translated:none))<jovan-table>])
    show text:none
    show raw:none
    show ref:none
    show line:none
    show heading:none
    show quote:q=>q.body
    show math.equation:none
    show list:none
    show enum:none
    show parbreak:none
    show pagebreak:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jovan-source-note>])}
    pdf.artifact(body)
  }
  let deferred()=context{
    for (i,r) in query(<jovan-table>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,above:9pt,below:3pt,sticky:true,text(size:8pt,[#text(font:semibold,weight:"semibold")[Table #r.n.] #r.title]))}
      table-body(r.body)
      if r.note!=none{block(text(size:8pt,r.note))}
      if r.translated!=none{block(text(size:8pt,r.translated))}
    }
  }
  if mode=="supplement"{title();sub("Supplementary material","supplement");if present("supplement"){refs()}}
  else if mode=="tables"{title();capture(all-body());deferred();sub("Table titles","table-legends")}
  else{
    masthead()
    title()
    identity()
    if named{counter(footnote).update(0)}
    opening()
    all-body()
    if named{
      sub("Author contributions","author-contributions")
      sub("Conflicts of interest","conflicts")
    }
    let safe(k)=if named{k}else{k+"-blind"}
    sub("Ethics",safe("ethics"))
    sub("AI disclosure",safe("ai-declaration"))
    sub("Data availability",safe("data-availability"))
    if named{
      if present("acknowledgements") or present("funding"){
        block(width:100%,above:9pt,below:9pt,sticky:true,text(font:semibold,weight:"semibold")[Acknowledgments])
        if present("acknowledgements"){s("acknowledgements")}
        if present("funding"){s("funding")}
        parbreak()
      }
    }
    refs()
    sub("Figure captions","figure-legends")
    sub("Table titles","table-legends")
    if present("supplement"){if mode=="complete"{sub("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
  }
}
