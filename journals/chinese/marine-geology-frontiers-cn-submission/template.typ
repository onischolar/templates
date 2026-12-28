#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set text(font:zh-serif,lang:"zh")
  let val(k)=meta.at(k,default:none)
  let has(v)=v!=none and v!="" and v!=[]
  let aa=if meta.is_blind{()}else{meta.authors}
  let units-raw=aa.map(a=>a.affiliation_list).flatten()
  let units=units-raw.map(u=>u.name).filter(has).dedup()
  let tr(u)=units-raw.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
  let flow(body,font:zh-serif,sz:10.5pt,baseline:28.95pt,indent:0pt,justify:false,language:"zh")={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:language)
    set par(leading:baseline - sz,spacing:baseline - sz,first-line-indent:(amount:indent,all:true),justify:justify)
    body
  }
  let centerline(b,font:zh-serif,sz:10.5pt,advance:28.95pt,above:0pt,below:0pt,bold:false)=align(center,block(sticky:true,above:above,below:below,flow(text(weight:if bold{"bold"}else{"regular"},b),font:font,sz:sz,baseline:advance)))
  let field(k,v)=if has(v){block(above:3pt,[#strong(k)#v])}
  let credits(en:false)={
    let k=if en{"name_en"}else{"name"}
    let authors=aa.filter(a=>has(a.at(k,default:none)))
    let uu=units.filter(u=>not en or tr(u)!=none)
    if authors.len()>0{
      centerline(authors.map(a=>{
        let ids=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in uu).map(u=>str(units.position(v=>v==u)+1))
        [#a.at(k)#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
      }).join(if en{", "}else{"，"}),font:if en{latin-serif}else{kai},sz:if en{10.5pt}else{12pt},above:19pt)
    }
    if uu.len()>0{
      let p=uu.map(u=>[
        #if units.len()>1{[#(units.position(v=>v==u)+1) ]}#if en{tr(u).name_en}else{u}
      ]).join(if en{"; "}else{"；"})
      centerline(if en{[(#p)]}else{[（#p）]},font:if en{latin-serif}else{zh-serif},sz:if en{7.5pt}else{9pt},advance:if en{20.5pt}else{24.8pt},above:18pt,below:17pt)
    }
  }
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer-descent:1.1pt,footer:context {
    set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    align(right,counter(page).display("1"))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  let first-primary(node) = {
    if node.func() == heading and node.at("depth", default: 1) == 1 { node }
    else if node.has("children") {
      node.children.map(first-primary).find(x => x != none)
    }
    else if node.has("body") { first-primary(node.body) }
    else { none }
  }
  let first-raw-heading = first-primary(slots.at("body", default: []))
  set heading(numbering:(..ns)=>{
    let xs=ns.pos()
    let shift=if first-raw-heading!=none and first-raw-heading.body==[引言]{1}else{0}
    if xs.first()==1 and shift==1{""}else{
      numbering("1.1",xs.first() - shift,..xs.slice(1))
    }
  })
  show heading:it=>block(sticky:true,above:12pt,below:13.5pt,{
    set text(font:if it.level>=3{kai}else{zh-sans},size:if it.level==1{14pt}else{10.5pt},weight:"regular")
    set par(first-line-indent:0pt,justify:false)
    it
  })
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:it=>pad(bottom:12pt,it)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(separator:line(length:28%,stroke:.45pt),clearance:6pt,gap:5pt,indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  v(12.2pt)
  centerline(meta.title,font:zh-sans,sz:26pt,advance:71.7pt,below:9pt)
  if has(val("subtitle")){centerline([——#val("subtitle")],font:zh-sans,sz:18pt,advance:32pt,below:9pt)}
  credits()
  flow({
    if "abstract" in slots {
      block([#text(font:zh-sans)[摘  要：]#slots.abstract])
    }
    if meta.keywords_list.len()>0{block(above:18.45pt,[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")])}
    if has(val("clc")) or has(val("document_code")){
      block(above:18.45pt,[#if has(val("clc")){[中图分类号：#val("clc")]}#if has(val("clc")) and has(val("document_code")){h(2em)}#if has(val("document_code")){[文献标志码：#val("document_code")]}])
    }
  },font:kai,justify:true)
  if not meta.is_blind{
    flow({field("作者简介：",val("first_bio"));field("基金项目：",val("funding"))},sz:9pt,baseline:16.55pt)
  }
  flow(slots.body, indent:2em,justify:true)
  if "appendix" in slots{
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    flow(app,indent:2em,justify:true)
  }
  if not meta.is_blind and "acknowledgements" in slots{flow(field("致谢：",slots.acknowledgements),indent:2em,justify:true)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    flow({
      block(sticky:true,above:9pt,below:7.55pt,strong[参考文献：])
      render-bib(slots.at("bib_manual",default:none), hanging-indent:4.5pt)
      for e in slots.bib_entries{
        block(width:100%,below:7.55pt,{
          set par(hanging-indent:4.5pt)
          [#if e.target!=none{[#metadata(none)#label(e.target)]}#if e.label!=none{e.label;h(.28em)}#e.body]
        })
      }
    },sz:9pt,baseline:16.55pt)
  }
  if has(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    if has(val("title_en")){centerline(val("title_en"),font:latin-serif,sz:15pt,advance:25pt,bold:true,above:16pt)}
    credits(en:true)
    flow({
      field("Abstract: ",slots.at("abstract-en",default:none))
      if meta.keywords_en_list.len()>0{block(above:7.65pt,[#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
    },font:latin-serif,baseline:18.15pt,justify:true,language:"en")
  }
}
