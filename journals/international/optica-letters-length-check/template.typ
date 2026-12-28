#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units=authors.map(membership).flatten().dedup()
  let corresponding=authors.find(a=>a.name==get("corresponding_author"))
  let rank(a)=membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let color=rgb("#696969")
  let link-color=rgb("#2e2eb1")
  let name-list=authors.map(a=>{
    let i=rank(a)
    let n=i
    let s=if corresponding!=none and a.name==corresponding.name{text("*")}else{[]}
    [#smallcaps(a.name)#super([#n#if n!="" and s!=[]{[,]}#s])]
  })
  let np(font,size,lead,body,weight:"regular",style:"normal",fill:black)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,font:font,size:size,weight:weight,style:style,fill:fill)
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  let letter=if get("article_type")=="Memorandum"{"Memorandum"}else{"Letter"}
  set page(paper:"us-letter",columns:2,margin:(inside:47.8pt,outside:41.8pt,top:45.8pt,bottom:43pt),
    header-ascent:11pt,footer:none,numbering:none,header:context{
      set par(first-line-indent:0pt)
      set text(font:latin-sans,size:6.6pt)
      grid(columns:(1fr,1fr),align:(left,right),inset:(x:6pt,y:2pt),stroke:(top:.4pt,bottom:.4pt),
        letter,str(counter(page).get().first()))
    })
  set columns(gutter:24pt)
  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:1.9pt,spacing:1.9pt,justify:true)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  let front=block(width:100%,{
    v(58pt)
    np(latin-sans,20pt,3pt,meta.title,weight:"bold")
    if authors.len()>0{
      v(13pt)
      let names=if name-list.len()==1{name-list.first()}else{name-list.slice(0,-1).join([, ])+[ and ]+name-list.last()}
      np(latin-sans,11.4pt,2pt,names,weight:"bold",fill:color)
      if units.len()>0{
        v(4.5pt)
        for (i,u) in units.enumerate(){np(latin-serif,8pt,2pt,[#super(str(i+1))#u],style:"italic")}
      }
      for a in authors.filter(a=>a.at("email",default:"")!=""){
        let chosen=corresponding!=none and a.name==corresponding.name
        let i=rank(a)
        let marker=if chosen{"*"}else{i}
        np(latin-serif,8pt,2pt,[#super(marker)#link("mailto:"+a.email,a.email)],style:"italic",fill:link-color)
      }
      if get("author_note")!=""{np(latin-serif,8pt,2pt,get("author_note"),style:"italic")}
    }
    if get("compiled_on")!=""{v(5pt);np(latin-sans,7.5pt,2pt,[Compiled #get("compiled_on")])}
  })
  place(top,scope:"parent",float:true,clearance:14pt,front)
  if "abstract" in slots{
    block(width:100%,{
      set text(font:latin-serif,size:10pt,weight:"bold")
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      slots.abstract
    })
    v(11pt)
  }
  set par.line(numbering:n=>text(font:latin-serif,size:4.7pt,str(n)),number-align:right,
    number-margin:left,number-clearance:6pt,numbering-scope:"document") if meta.at("line_numbers",default:true)
  set heading(numbering:(..args)=>{
    let n=args.pos(); let k=n.last()
    if n.len()==1{numbering("1.",k)}else if n.len()==2{numbering("A.",k)}
    else if n.len()==3{numbering("1.",k)}else{numbering("(a)",k)}
  })
  show heading:set text(font:latin-sans,size:9.5pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):e=>{
    let n=if e.numbering!=none{context counter(heading).display(e.numbering)}else{[]}
    block(width:100%,sticky:true,[#n#if e.numbering!=none{h(.5em)}#upper(e.body)])
  }
  show heading.where(level:3):set text(size:9pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:9pt,style:"italic")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:8.5pt)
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
  if disclosures!=""{note([Disclosures.],disclosures)}
  if data!=""{note([Data availability.],data)}
  if get("supplemental_document")!=""{note([Supplemental document.],get("supplemental_document"))}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
  }
}
