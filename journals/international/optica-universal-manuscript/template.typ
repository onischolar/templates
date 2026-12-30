#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let profile=get("journal_profile")
  let authors=if meta.is_blind{()}else{meta.authors}
  let au(a)={let raw=authors.map(b=>b.at("affiliation_list",default:())).flatten();a.at("affiliation_list",default:()).map(u=>{let key=u.at("name",default:"");let v=raw.find(x=>x.at("name",default:"")==key and x.at("name_en",default:"") not in ("",none));if v!=none{v.name_en}else{key}}).filter(v=>v not in ("",none)).dedup()}
  let units=authors.map(au).flatten().dedup()
  let corresponding=authors.find(a=>a.name==get("corresponding_author"))
  let ranks(a)=au(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let color=rgb("#696969")
  let link-color=rgb("#2e2eb1")
  let name-list=authors.map(a=>{
    let n=ranks(a)
    let s=if corresponding!=none and a.name==corresponding.name{text("*")}else{[]}
    [#smallcaps(a.name)#super([#n#if n!="" and s!=[]{[,]}#s])]
  })
  let np(font,size,lead,body,weight:"regular",style:"normal",fill:black)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,font:font,size:size,weight:weight,style:style,fill:fill)
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:117pt,y:93.6pt),header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,leading:2pt,spacing:2pt,justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),number-align:right,
    number-margin:left,number-clearance:12pt,numbering-scope:"document") if meta.at("line_numbers",default:true)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  np(latin-sans,16pt,2.5pt,meta.title,weight:"bold")
  if authors.len()>0{
    v(.15in)
    let names=if name-list.len()==1{name-list.first()}else{name-list.slice(0,-1).join([, ])+[ and ]+name-list.last()}
    np(latin-sans,12pt,2pt,names,weight:"bold",fill:color)
    if units.len()>0{
      v(4.5pt)
      for (i,u) in units.enumerate(){np(latin-serif,9pt,2pt,[#super(str(i+1))#u],style:"italic")}
    }
    for a in authors.filter(a=>a.at("email",default:"")!=""){
      let chosen=corresponding!=none and a.name==corresponding.name
      let marker=if chosen{"*"}else{ranks(a)}
      np(latin-serif,8pt,2pt,[#super(marker)#link("mailto:"+a.email,a.email)],style:"italic",fill:link-color)
    }
    if get("author_note")!=""{np(latin-serif,8pt,2pt,get("author_note"),style:"italic")}
  }
  if "abstract" in slots{
    v(16pt)
    block(width:100%,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      [#strong[Abstract: ]#slots.abstract]
    })
    v(9pt)
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len() < 4{numbering("1.1.",..n)}else{numbering("(1)",n.last())}
  })
  show heading:set text(font:latin-sans,size:10pt)
  show heading:set block(above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:9pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:9pt,style:"italic")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>(top:if y==0 {1pt},bottom:if y==0 {.5pt}),inset:(x:3pt,y:3pt),align:center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  // Rebuild the ruled table outside its own show rule, preserving PDF/UA table semantics.
  let ruled(t)={
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      let fields=t.fields()
      let children=fields.remove("children")
      fields.insert("stroke",none)
      table(..fields,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  // A Markdown table without a caption is a bare table, not a figure.
  // Keep its native table and add the last rule outside the table semantics.
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      align(center,block(breakable:true,stroke:(bottom:1pt),t))
    }else{t}
  }
  show figure.where(kind:table): f=>{
    let parts=oni-parts(f)
    if parts==none or parts.body.func()!=table {return f}
    let content=block(width:100%,breakable:true,{
      if parts.captions!=none {parts.captions}
      v(figure.gap,weak:true)
      align(center,ruled(parts.body))
      if parts.note!=none {parts.note}
      parts.footnotes
    })
    if f.placement==none {content}
    else {place(f.placement,scope:f.scope,float:true,content)}
  }
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if "appendix" in slots{
    let ap=slots.appendix
    let nodes=if ap.has("children"){ap.children}else{(ap,)}
    let titled=nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {[Appendix #numbering("A",n.first()):]}
      else {numbering("A.1",..n)}
    },supplement:[Appendix])
    show heading.where(level:1): h=>{
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      h
    }
    let app-number(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-number)
    show figure.where(kind:table):set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))],supplement:[Eq.])
    if not titled{heading(level:1,numbering:none)[Appendix A]}
    ap
  }
  let note(label,body)=block(width:100%,above:7pt,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    [#strong(label)#h(.45em)#body]
  })
  if not meta.is_blind{
    if get("funding")!=""{note([Funding.],get("funding"))}
    if "acknowledgements" in slots{note([Acknowledgment.],slots.acknowledgements)}
  }
  let disclosures=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  if disclosures!="" or profile!="jocn"{note([Disclosures.],disclosures)}
  if data!="" or profile!="jocn"{note([Data availability.],data)}
  if get("supplemental_document")!=""{note([Supplemental document.],get("supplemental_document"))}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
  }else if slots.at("bib_manual",default:none) not in (none,[],[ ]){
    heading(numbering:none)[References]
    slots.bib_manual
  }
  if not meta.is_blind {
    let bio=slots.at("biography",default:none)
    if bio not in (none,[],[ ]) or profile=="aop"{
      heading(numbering:none)[Author biographies]
      if bio not in (none,[],[ ]){
        set text(size:9pt)
        set figure(numbering:none,supplement:[],placement:none)
        set figure.caption(separator:[])
        bio
      }
    }
  }
}
