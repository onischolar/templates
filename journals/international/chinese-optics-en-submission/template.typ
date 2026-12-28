#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let p(x)=x not in (none,"",[],[ ])
  let f(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let raw=a.map(x=>x.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-name(x)=if p(x.at("name_en",default:none)){x.name_en}else{x.name}
  let en-unit(n)={
    let q=raw.find(u=>u.name==n and p(u.at("name_en",default:none)))
    if q!=none{q.name_en}else{n}
  }
  let author(x,zh:false)={
    let n=if zh{x.name}else{en-name(x)}
    let ids=x.affiliation_list.map(u=>u.name).filter(v=>v in units).dedup().map(v=>str(units.position(u=>u==v)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if x.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:12pt,pitch:20.7pt,ft:latin-serif,align-at:left,weight:"regular",style:"normal",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:ft,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:align-at==left)
    align(align-at,c)
  })
  set document(title:meta.title,author:a.map(en-name))
  set page(paper:"us-letter",margin:(x:116.5pt,top:72pt,bottom:116.5pt),numbering:"1",number-align:center+bottom,footer-descent:68%,header:{
    align(center,block(width:100%,below:0pt,{
      set text(font:latin-serif+zh-serif,size:10pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [中国光学#linebreak()Chinese Optics]
      line(length:100%,stroke:.4pt)
    }))
  },header-ascent:4%)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(justify:true,leading:8.7pt,spacing:14.7pt,first-line-indent:(amount:20pt,all:false))
  let head-number(..xs)={let ns=xs.pos();if ns.len()==1{str(ns.first())+"."}else{ns.map(str).join(".")}}
  set heading(numbering:head-number)
  show heading:set block(sticky:true,above:12pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  set table(stroke:(_,y)=>(top:if y==0 {.9pt},bottom:if y==0 {.5pt}),inset:(x:3pt,y:2pt),align:center)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  // Rebuild the ruled table outside its own show rule, preserving PDF/UA table semantics.
  let ruled(t)={
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      let fields=t.fields()
      let children=fields.remove("children")
      fields.insert("stroke",none)
      table(..fields,table.header(table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),..children.slice(1),table.hline(stroke:.9pt))
    }else{t}
  }
  // A Markdown table without a caption is a bare table, not a figure.
  // Keep its native table and add the last rule outside the table semantics.
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      align(center,block(breakable:true,stroke:(bottom:.9pt),t))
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
  set math.equation(numbering:"(1)",number-align:end,supplement:[Eq.])
  set footnote.entry(separator:line(length:45%,stroke:.45pt),clearance:7pt,gap:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,fs:18pt,pitch:24.8pt,align-at:center,weight:"bold",below:10pt,sticky:true)
  if a.len()>0{
    row(a.map(x=>author(x)).join(", "),fs:10pt,pitch:15pt,align-at:center,weight:"bold",below:5pt,sticky:units.len()>0)
    if units.len()>0{
      row(units.enumerate().map(((i,n))=>[#if units.len()>1{super(str(i+1))}#en-unit(n)]).join(linebreak()),fs:10pt,pitch:13pt,style:"italic",align-at:center,below:5pt)
    }
    let contact=if p(f("corresponding")){f("corresponding")}else{a.filter(x=>x.at("corresponding",default:false)).map(x=>x.at("email",default:"")).filter(p).join("; ")}
    if p(contact){row([\*Corresponding author, E-mail: #contact],fs:10pt,pitch:13pt,style:"italic",align-at:center,below:4pt)}
  }
  if p(s("abstract")){row([#strong[Abstract:] #s("abstract")],below:6pt)}
  if meta.keywords_list.len()>0{row([#strong[Key words:] #meta.keywords_list.join("; ")],below:12pt)}
  let zh=p(f("title_zh")) or p(s("abstract-zh")) or p(f("keywords_zh"))
  if zh{
    if p(f("title_zh")){row(f("title_zh"),fs:22pt,pitch:28.6pt,ft:zh-serif,align-at:center,above:8pt,below:7pt,sticky:true)}
    let za=a.filter(x=>x.name.match(regex("\p{Han}"))!=none)
    if za.len()>0{
      row(za.map(x=>author(x,zh:true)).join("，"),fs:14pt,pitch:20pt,ft:zh-serif,align-at:center,sticky:true)
      let zu=units.enumerate().filter(((i,n))=>n.match(regex("\p{Han}"))!=none)
      if zu.len()>0{row(zu.map(((i,n))=>[(#if units.len()>1{[#(i+1). ]}#n)]).join(linebreak()),fs:10pt,pitch:15pt,ft:zh-serif,align-at:center,below:6pt)}
    }
    if p(s("abstract-zh")){row([#text(font:zh-sans,weight:"bold")[摘 要：]#s("abstract-zh")],fs:9pt,pitch:19pt,ft:zh-serif)}
    if p(f("keywords_zh")){row([#text(font:zh-sans,weight:"bold")[关键词：]#f("keywords_zh")],fs:9pt,pitch:19pt,ft:zh-serif)}
    if p(f("clc")) or p(f("document_code")){row([#if p(f("clc")){[#strong[中图分类号：]#f("clc")]}#if p(f("document_code")){[#if p(f("clc")){[　　]}#strong[文献标识码：]#f("document_code")]}],fs:9pt,pitch:19pt,ft:zh-serif,below:6pt)}
  }
  // Numeric CSL citations are rendered on the text baseline, as required by the English guide.
  let content-text(c)=if c.func()==[].func(){c.children.map(content-text).join()}else{c.fields().at("text",default:"")}
  {
    show super:x=>{let q=content-text(x.body);if q.starts-with("[") and q.ends-with("]") and q.match(regex("[0-9]"))!=none{q.replace(regex(",\\s*"),", ")}else{x}}
    s("body")
    if p(s("appendix")){
    let ap=s("appendix")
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
    let app-number(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-number)
    show figure.where(kind:table):set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    if not titled{heading(level:1,numbering:none)[Appendix A]}
    ap
  }
  }
  if named and (p(s("acknowledgements")) or p(f("funding"))){
    heading(numbering:none)[Acknowledgements]
    if p(s("acknowledgements")){s("acknowledgements")}
    if p(f("funding")){f("funding")}
  }
  if p(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,above:12pt,below:8pt,text(weight:"bold")[References:])
    if p(f("translated_refs")) and slots.bib_entries.len()>0{
      let translations=(:)
      for line in f("translated_refs").split("\n"){
        let fields=line.split("=")
        if fields.len()>1 and fields.first()!=""{translations.insert(fields.first(),fields.slice(1).join("="))}
      }
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7.3pt,spacing:9pt)
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,if e.label!=none{e.label}else{[]},{
          [#if e.lang=="zh" and p(translations.at(e.key,default:none)){text(translations.at(e.key))}else{e.body}#if e.target!=none{label(e.target)}]
        })
      }
    }else{render-bib(s("bibliography"),size:10pt,leading:7.3pt,entry-spacing:9pt)}
  }
  if named{
    let b1=f("first_bio")
    let b2=f("corresponding_bio")
    let ph1=s("first-author-photo")
    let ph2=s("corresponding-author-photo")
    if p(b1) or p(b2) or p(ph1) or p(ph2){
      block(sticky:true,above:12pt,below:8pt,text(weight:"bold")[Author biographies:])
      let portrait(ph)={show figure.where(kind:image):x=>x.body.fields().at("children",default:(x.body,)).first();ph}
      let bio(b,ph)=block(width:100%,breakable:false,{
        if p(ph) and p(b){grid(columns:(auto,1fr),column-gutter:12pt,align:left+top,portrait(ph),row(b))}
        else if p(ph){portrait(ph)}else if p(b){row(b)}
      })
      if p(b1) or p(ph1){bio(b1,ph1)}
      if p(b2) or p(ph2){bio(b2,ph2)}
    }
    if p(f("contact")){row([#strong[Contact information:] #f("contact")],above:6pt)}
  }
  if p(f("innovation")){row([#strong[Innovations:] #f("innovation")],above:12pt)}
}
