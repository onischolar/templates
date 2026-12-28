#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let short-title=get("running_title")
  let short-authors=if meta.is_blind{""}else{get("running_authors")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(inside:131.5pt,outside:104.9pt,top:168pt,bottom:116.4pt),
    header-ascent:11pt,footer-descent:13pt,numbering:none,header:context{
      let p=counter(page).get().first()
      if p>1{
        set text(font:latin-serif,size:8pt)
        if calc.even(p){[ #strong(str(p))#h(12pt)#emph(short-authors) ]}
        else{align(right,[#emph(short-title)#h(12pt)#strong(str(p))])}
      }
    },
    footer:context{if counter(page).get().first()==1{align(center,text(font:latin-serif,size:8pt,weight:"bold","1"))}})
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:15pt,leading:3pt,spacing:3pt,justify:true)
  let front(body,size,gap,bold:false,italic:false)=block(width:100%,above:gap,below:0pt,{
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    align(center,text(body,size:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"}))
  })
  v(56pt)
  front(meta.title,10pt,0pt,bold:true)
  if authors.len()>0{
    v(17pt)
    for a in authors{
      front(a.name,8pt,8pt)
      let u=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
      if u!=""{front(u,8pt,0pt,italic:true)}
      let email=a.at("email",default:"")
      if email!=""{front(link("mailto:"+email,email),8pt,0pt)}
    }
  }
  set footnote(numbering:"a")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  if not meta.is_blind and get("author_note")!=""{footnote(get("author_note"))}
  if "abstract" in slots{
    v(17pt)
    block(width:100%,inset:(x:18pt),{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      slots.abstract
      let kw=meta.at("keywords_list",default:())
      if kw.len()>0{parbreak();[ _Keywords:_ #kw.join("; "). ]}
      if get("msc")!=""{parbreak();[2020 Mathematics Subject Classification: #get("msc")]}
    })
  }
  set heading(numbering:"1.1.")
  show heading:set block(above:11pt,below:7pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):it=>block(width:100%,sticky:true,text(it.body,size:10pt,style:"italic",weight:"bold"))
  show heading.where(level:1):it=>{
    if it.numbering!=none{counter(math.equation).update(0)}
    it
  }
  set math.equation(numbering:n=>{
    let sec=calc.max(1,counter(heading).get().at(0,default:1))
    "("+str(sec)+"."+str(n)+")"
  })
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(stroke:(_,y)=>(top:if y==0 {.7pt},bottom:if y==0 {.5pt}),inset:3pt)
  show table:set text(size:8pt)
  show table:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  // Rebuild the ruled table outside its own show rule, preserving PDF/UA table semantics.
  let ruled(t)={
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      let fields=t.fields()
      let children=fields.remove("children")
      fields.insert("stroke",none)
      table(..fields,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.5pt)),..children.slice(1),table.hline(stroke:.7pt))
    }else{t}
  }
  // A Markdown table without a caption is a bare table, not a figure.
  // Keep its native table and add the last rule outside the table semantics.
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      align(center,block(breakable:true,stroke:(bottom:.7pt),t))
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
  slots.body
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading(numbering:none)[Acknowledgments]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  if data!=""{heading(numbering:none)[Data Availability];data;parbreak()}
  if not meta.is_blind and get("orcid")!=""{heading(numbering:none)[ORCID];get("orcid");parbreak()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    set text(size:9pt)
    let refs=slots.bib_entries.map(e=>e+(label: "["+str(e.index)+"]",))
    {render-bib(slots.at("bib_manual", default: none),leading:2pt,entry-spacing:2pt);if refs.len()>0{oni-bib-default(mode:"grid",entries:refs,leading:2pt,entry-spacing:2pt)}}
  }
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let n=args.pos()
      if n.len()==1{"Appendix "+numbering("A.",n.first())}else{numbering("A.1.",..n)}
    })
    set math.equation(numbering:n=>{
      let a=numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))
      "("+a+"."+str(n)+")"
    })
    slots.appendix
  }
}
