
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let some(v)=v!=none and v!=""
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(some).dedup()
  let tr(u)=records.find(x=>x.name==u and some(x.at("name_en",default:none)))
  let credits(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>some(a.at(k,default:none)))
    let uu=units.filter(u=>not en or tr(u)!=none)
    if aa.len()>0 {align(center,block(sticky:true,below:4pt,aa.map(a=>{
      let ns=a.affiliation_list.map(r=>r.name).dedup().filter(u=>u in uu).map(u=>str(units.position(x=>x==u)+1))
      [#a.at(k)#if units.len()>1 and ns.len()>0 {super(ns.join(","))}]
    }).join(if en {", "}else{"，"})))}
    if uu.len()>0 {align(center,block(sticky:true,below:6pt,uu.map(u=>[
      #if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#if en {tr(u).name_en}else{u}
    ]).join(if en {"; "}else{"；"})))}
  }
  let flow(body,font:zh-serif,sz:10.5pt,advance:16pt,locale:"zh",indent:0pt,justify:false)={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:locale)
    set par(leading:advance - sz,spacing:advance - sz,justify:justify,first-line-indent:(amount:indent,all:true))
    body
  }
  let field(k,v,sticky:false)=if some(v) {block(sticky:sticky,above:4pt,[#strong(k)#v])}
  let section(title)=block(sticky:true,above:10pt,below:6pt,text(font:zh-sans,weight:"bold",title))
  let note-kind=<lnnu-jykx-printed-note>
  let note-tag(n)=label("lnnu-jykx-note-"+str(n))
  let circle(n)=numbering("①",n)
  let foot-fields=()
  if named and some(val("biographies")) {
    foot-fields.push([#strong[作者简介：]#val("biographies").split("\n").join(linebreak())])
  }
  if named and some(val("funding")) {foot-fields.push([#strong[基金项目：]#val("funding")])}
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    numbering(if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else{"（1）"},n.last())
  })
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>{
    if foot-fields.len()>0 and e.note.body==foot-fields.join(linebreak()) {
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      block(above:10pt,[#line(length:24%,stroke:.4pt)#linebreak()#e.note.body])
    }
  }
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  align(center,block(sticky:true,below:8pt,[
    #text(font:zh-sans,size:16pt,weight:"bold",meta.title)
    #if foot-fields.len()>0 {footnote(numbering:_=>[],foot-fields.join(linebreak()))}
  ]))
  if some(val("subtitle")) {align(center,block(sticky:true,below:7pt,text(size:13pt,[——#val("subtitle")])) )}
  flow({
    credits()
    field("摘要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"))}
  })
  {
    show footnote:n=>context {
      let i=query(selector(note-kind).before(here(),inclusive:false)).len()+1
      [#metadata(n.body)#note-kind#super(link(note-tag(i),circle(i)))]
    }
    flow(slots.body,indent:2em,justify:true)
  }
  context {
    let notes=query(note-kind)
    if notes.len()>0 {
      section([注释])
      for (i,n) in notes.enumerate() {
        block(above:4pt,below:4pt,[
          #metadata(none)#note-tag(i+1)#link(n.location(),circle(i+1))#h(.45em)#n.value
        ])
      }
    }
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    section([参考文献])
    show:flow.with(sz:9pt,advance:14pt)
    {set par(first-line-indent:0pt,hanging-indent:17pt);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries {
      block(width:100%,inset:(left:17pt),below:5pt,{
        set par(first-line-indent:(amount:-17pt,all:true))
        [#if e.target!=none {[#metadata(none)#label(e.target)]}#if e.label!=none {e.label;h(.35em)}#e.body]
      })
    }
  }
  if some(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow.with(font:latin-serif,locale:"en")
    if some(val("title_en")) {align(center,block(sticky:true,above:10pt,below:7pt,text(size:14pt,weight:"bold",[
      #val("title_en")#if some(val("subtitle_en")) {[: #val("subtitle_en")]}
    ])))}
    credits(en:true)
    field("Abstract: ",slots.at("abstract-en",default:none))
    if meta.keywords_en_list.len()>0 {field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if "appendix" in slots {
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        flow(appendix-content,indent:2em,justify:true)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
