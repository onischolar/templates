#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none), "data-availability": slots.at("data-availability-blind", default: none))} else {slots}
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let code=m("lang_code",d:"en")
  let blue=rgb("#004071")
  let serif=latin-serif
  let sans=("Nimbus Sans",)+latin-sans
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  let compact(t)={
    let words=t.split(" ")
    let out=()
    for w in words { if (out + (w,)).join(" ").len() <= 48 {out.push(w)} else {break} }
    if out.len() == 0 {"RMxAA"} else {out.join(" ") + if out.len() < words.len() {" …"} else {""}}
  }
  set page(paper:"us-letter",margin:20mm,columns:2,numbering:"1",number-align:bottom+right,
    header:context if counter(page).get().first()>1{
      set text(font:sans,size:7.5pt)
      grid(columns:(1fr,auto),compact(if has(m("short_title")){m("short_title")}else{meta.title}),if people.len()>0{compact(people.first().name)})
    })
  set columns(gutter:5mm)
  set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:3mm,leading:1.9pt,spacing:1.9pt)
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      let n=counter(math.equation).at(e.location()).first()
      let number=if e.numbering=="(1)"{numbering("(1)",n)}else{[(#numbering("A1",calc.max(1,counter(heading).at(e.location()).first()),n))]}
      link(r.target,[Equation #number])
    }else{r}
  }
  set heading(numbering:"1.1.")
  show heading:set text(font:sans,size:8.5pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:10.9pt,below:4pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>{
    set text(font:sans,size:9.5pt,weight:"bold",fill:blue)
    upper(h)
  }
  show figure.caption:set text(font:sans,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt)
  show: oni-figures
  show footnote.entry:set text(size:7pt,top-edge:7pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.4pt,spacing:1.4pt)
  let affiliations(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
  let units=people.map(affiliations).flatten().dedup()
  let title-block()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:12pt,sticky:true,text(font:sans,size:7.6pt,weight:"bold",[Revista Mexicana de Astronomía y Astrofísica]))
    block(width:100%,sticky:true,below:8pt,text(size:20pt,weight:"bold",top-edge:20pt,bottom-edge:0pt,meta.title))
    if people.len()>0{
      block(width:100%,below:6pt,{
        set text(font:sans,size:10.4pt,weight:"bold")
        for (i,a) in people.enumerate(){
          if i>0{if i==people.len()-1{[ and ]}else{[, ]}}
          a.name
          if has(a.at("orcid",default:"")){[ #link("https://orcid.org/"+a.orcid)[ORCID]]}
          if affiliations(a).len()>0{super(affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        }
      })
      for (i,u) in units.enumerate(){block(width:100%,text(size:8pt,style:"italic",[#super(str(i+1)) #u]))}
      if has(m("collaboration_note")){block(width:100%,text(size:8pt,style:"italic",m("collaboration_note")))}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:5pt,below:8pt,text(font:sans,size:7.4pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
    for (k,label) in (("en",[Abstract]),("es",[Resumen])){
      let abs=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
      if has(abs){block(width:100%,fill:rgb("#c4d1e0"),inset:7pt,above:4pt,below:4pt,{
        set text(font:sans,size:8pt,top-edge:8pt,bottom-edge:0pt)
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:true)
        block(width:100%,below:4pt,text(size:8.5pt,fill:blue,weight:"bold",label))
        abs
      })}
    }
    if not blind and (has(m("corresponding_author")) or has(m("corresponding_email"))){
      block(width:100%,above:5pt,text(font:sans,size:7.5pt,[#strong[Corresponding author:] #m("corresponding_author") #if has(m("corresponding_email")){[ E-mail: #m("corresponding_email")]}]))
    }
    line(length:100%,stroke:.5pt)
  }
  place(top,scope:"parent",float:true,clearance:8pt,title-block())
  if m("line_numbers",d:true){
    set par.line(numbering:n=>text(size:6pt,fill:gray,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:5pt)
    show table:set par.line(numbering:none)
    show figure:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    show raw.where(block:true):set par.line(numbering:none)
    s("introduction")
    s("body")
  }else{s("introduction");s("body")}
  let field(label,c,numbered:false)=if has(c){if numbered{heading(label)}else{heading(numbering:none,label)};c;parbreak()}
  field([Conclusions],s("conclusions"),numbered:true)
  s("figures")
  s("tables")
  if not blind{field([Acknowledgements],s("acknowledgements"),numbered:true)}
  field([Funding],if blind{s("funding-blind")}else{s("funding")})
  field([Conflict of interest],if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
  field([Facilities],s("facilities"))
  field([Data availability],s("data-availability"))
  field([AI disclosure],s("ai-disclosure"))
  field([Notes],s("notes"))
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,[REFERENCES])
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:9pt,leading:1.9pt,entry-spacing:1.9pt)
  }
}
