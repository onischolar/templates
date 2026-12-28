#import "/__oni__/prelude.typ": latin-serif, oni-parts
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,(),[])
  let part=get("output_part",d:"preview")
  let blind=meta.is_blind
  let au=if blind{()}else{get("authors",d:())}
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let fn(x,p,w:"regular",i:"normal")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,x)
  let href(uri,s)=link(uri,s.replace(regex("[@._/-]"),m=>m.text+str(sym.zws)))
  let orcid(a)={
    let id=a.at("orcid",default:"")
    if has(id){
      let u=if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id}
      href(u,u)
    }
  }
  let line-gap=1.55pt
  set document(title:meta.title,author:au.map(name))
  set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:line-gap,spacing:line-gap,first-line-indent:0pt)
  if au.len()>0{
    page(paper:"a4",margin:.5in,header:none,footer:none,{
      set par(justify:false)
      block(width:100%,below:18pt,sticky:true,align(center,fn("TITLE PAGE",20pt,w:"bold")))
      [#strong[Title:] #meta.title]
      parbreak()
      let es=get("title_es")
      if has(es){[#strong[Título:] #es];parbreak()}
      block(width:100%,above:14pt,sticky:true,strong[Author’s/authors’ name(s) in order of appearance:])
      let rows=get("biographies").split("\n")
      let p(label,value)=if has(value){[#strong(label) #value];parbreak()}
      for (i,a) in au.enumerate(){
        v(8pt)
        p("Name:",name(a))
        for u in own(a).dedup(key:u=>u.name){
          p("Affiliation (University):",if has(u.at("name_en",default:"")){u.name_en}else{u.name})
        }
        let em=a.at("email",default:"")
        if has(em){p("E-mail address:",href("mailto:"+em,em))}
        p("ORCID no:",orcid(a))
        p("Telephone:",a.at("telephone",default:if i==0{get("telephone")}else{""}))
        p("Bio:",a.at("biography",default:a.at("bio",default:rows.at(i,default:""))))
      }
      v(10pt)
      p("Funding or grants:",get("funding_statement"))
      p("Acknowledgements:",slots.at("acknowledgements",default:none))
      p("Declaration:",get("originality_statement"))
    })
  }
  if part!="cover" or blind{
    set page(width:170mm,height:240mm,margin:(x:20mm,top:20mm,bottom:22mm),header:none,footer-descent:0%,footer:context{
      let i=here().page()-locate(<porta-manuscript>).page()+1
      align(center,move(dy:2pt,fn(str(i),10pt)))
    })
    [#metadata(none)<porta-manuscript>]
    block(width:100%,below:11.5pt,sticky:true,fn(meta.title,14pt,w:"bold"))
    let pair(l,body,kw,tag)={
      if has(body){
        block(width:100%,inset:(left:10mm),above:0pt,below:0pt,{
          set par(leading:1.35pt,spacing:1.35pt)
          fn([#strong(l) #body],9pt)
        })
      }
      if has(kw){
        block(width:100%,inset:(left:10mm),above:1.35pt,below:0pt,fn([#strong(tag) #kw],9pt))
      }
    }
    let kw=get("keywords_list",d:())
    pair("ABSTRACT:",slots.at("abstract",default:none),kw.join(", "),"Key words:")
    let es=get("title_es")
    if has(es){block(width:100%,above:11.5pt,below:4pt,sticky:true,pad(left:10mm,fn(es,12pt)))}
    pair("RESUMEN:",get("abstract_es"),get("keywords_es"),"Palabras clave:")
    set heading(numbering:"1.1.")
    show heading:e=>{
      let d=e.level
      let n=if e.numbering!=none{counter(heading).display(e.numbering)}
      let v=[#if has(n){n;h(.45em)}#e.body]
      block(width:100%,sticky:true,above:if d==1{10pt}else{5pt},below:2pt,
        fn(if d==1{smallcaps(v)}else{v},10pt,w:if d<=2{"bold"}else{"regular"},i:if d>=3{"italic"}else{"normal"}))
    }
    show quote.where(block:true):it=>block(width:100%,above:5pt,below:5pt,inset:(left:10mm,right:10mm),{
      set par(leading:1.35pt,spacing:1.35pt)
      fn(it.body,9pt)
    })
    set footnote(numbering:"1")
    show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
    set figure(placement:none,gap:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>align(center,fn(c,if c.kind==table{10pt}else{9pt},i:"italic"))
    set table(stroke:(_,y)=>(top:if y==0 {.45pt},bottom:if y==0 {.45pt}),inset:(x:4pt,y:2pt))
    show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    show table:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:false)
    let ruled-table(it)={
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:false)
      let xs=it.children
      let cn=it.columns.len()
      if cn>0 and xs.len()>1 and xs.first().func()==table.header and xs.first().children.len()==cn and xs.slice(1).all(x=>x.func()==table.cell and x.fields().at("colspan",default:1)==1 and x.fields().at("rowspan",default:1)==1){
        let ps=it.fields()
        let _=ps.remove("children")
        ps.insert("stroke",none)
        let heads=xs.first().children
        let cells=xs.slice(1).map(x=>{
          let f=x.fields()
          let b=f.remove("body")
          let n=b.func()==text and b.text.match(regex("^[+−-]?[0-9.,:%]+$"))!=none
          if f.at("align",default:auto)==auto{
            f.insert("align",if n{center}else{left})
          }
          table.cell(..f,b)
        })
        table(..ps,table.hline(y:0,stroke:.45pt),
          table.header(..heads.map(x=>table.cell(align:center,smallcaps(x.body)))),
          table.hline(y:1,stroke:.45pt),..cells,table.hline(stroke:.45pt))
      }else{it}
    }
    show table:t=>{
      if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{{
      show table.cell: c => if c.y==0 {align(center,smallcaps(c))} else if c.body.func()==text and c.body.text.match(regex("^[+−-]?[0-9.,:%]+$"))!=none {align(center,c)} else {align(left,c)}
      align(left,block(breakable:true,stroke:(bottom:.45pt),t))
    }}
    }
    show figure.where(kind:table): f => {
      let parts=oni-parts(f)
      if parts==none or parts.body.func()!=table {return f}
      let whole=block({
        set par(first-line-indent:0pt,hanging-indent:0pt)
        if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
        align(center,ruled-table(parts.body))
        if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
        if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
        parts.footnotes
      })
      if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
    }
    let prose(c) = {
      set par(first-line-indent: (amount:20pt, all:true))
      show figure: set par(first-line-indent:0pt)
      show footnote.entry: set par(first-line-indent:0pt)
      show heading: set par(first-line-indent:0pt)
      show quote.where(block:true): set par(first-line-indent:0pt)
      c
    }
    prose(slots.body)
    let rr=slots.at("bib_entries",default:())
    if rr.len()>0 or has(slots.at("bibliography",default:none)){
      heading(level:1)[References]
      slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:rr,hanging-indent:10mm,leading:line-gap,entry-spacing:line-gap)
    }
    if has(slots.at("appendix",default:none)){prose(slots.appendix)}
  }
}
