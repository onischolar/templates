#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let head=zh-sans+latin-serif
  let a=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=18pt
  let style(body,size:10.5pt,font:cn,weight:"regular")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    text(font:font,size:size,weight:weight,body)
  }))
  let inline-field(label,body)=block(width:100%,{
    set par(first-line-indent:0pt)
    [#strong(label)#body]
  })
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:31.7mm,y:20mm),numbering:"1",number-align:center,
    footer-descent:4mm,header:counter(footnote).update(0))
  set text(font:cn,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set heading(numbering:(..args)=>{
    let p=args.pos();let n=p.at(-1,default:0)
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}
    else if p.len()==3{numbering("1．",n)}else{numbering("（1）",n)}
  })
  show heading.where(level:1):set text(font:zh-fangsong+latin-serif,size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:head,size:12pt)
  show heading.where(level:3):set text(font:cn,size:10.5pt)
  show heading.where(level:4):h=>context {
    text(weight:"regular", [#counter(heading).display(h.numbering) #h.body　])
  }
  show heading.where(level:1):set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt)
  show heading.where(level:2):set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt)
  show heading.where(level:3):set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt)
  show heading.where(level:1):set block(above:7pt,below:5pt,sticky:true)
  show heading.where(level:2):set block(above:7pt,below:5pt,sticky:true)
  show heading.where(level:3):set block(above:7pt,below:5pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set text(font:head,size:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):c=>context{
    let n=c.counter.get().first()
    let units=get("table_units").split("\n")
    let u=units.at(n - 1,default:"")
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      grid(columns:(45pt,1fr,45pt),column-gutter:4pt,
        align(left,[#h(18pt)表#n]),
        align(center,c.body),
        align(right,if u!=""{[(#u)#h(18pt)]}else{[]}))
    })
  }
  show figure.where(kind:image):f=>{
    if get("chart_dimensions")==true{
      let c=f.body.at("children",default:())
      let grid-body=c.at(0,default:none)
      let n=if grid-body!=none and grid-body.func()==grid{grid-body.children.len()}else{1}
      let dims=("1":(120mm,40mm),"2":(55mm,40mm),"3":(40mm,35mm),"6":(40mm,30mm),"9":(40mm,30mm))
      let key=str(n)
      if key in dims{let (w,h)=dims.at(key);set image(width:w,height:h,fit:"contain");f}else{f}
    }else{f}
  }
  set table(stroke:(x:.25pt,y:none),inset:(x:3pt,y:4pt),align:center)
  show table:set text(size:9pt)
  show table:t=>{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt)))
    }else{t}
  }
  let fund=if meta.is_blind{get("anonymous_funding")}else{get("funding")}
  if fund!=""{v(2pt)}
  style([#meta.title#if fund!=""{footnote(numbering:_=>"*",[基金项目：#fund])}],size:22pt,font:cn,weight:"bold")
  if fund!=""{counter(footnote).update(0)}
  if get("subtitle")!=""{v(4pt);style([——#get("subtitle")],size:22pt,font:cn,weight:"bold")}
  if a.len()>0{v(5pt);style(a.map(x=>x.name).join("　"),size:16pt,font:zh-kai+latin-serif)}
  if "abstract" in slots{v(7pt);{set text(font:zh-fangsong+latin-serif);inline-field([内容提要：],slots.abstract)}}
  if meta.keywords_list.len()>0{v(4pt);{set text(font:zh-fangsong+latin-serif);inline-field([关键词：],meta.keywords_list.join("；"))}}
  if get("clc")!=""{inline-field([中图分类号：],get("clc"))}
  inline-field([文献标识码：],[A#if get("article_number")!=""{[#h(1em)文章编号：#get("article_number")]}])
  if get("title_en")!="" or "abstract-en" in slots{
    v(10pt)
    if get("title_en")!=""{style([#get("title_en")#if get("subtitle_en")!=""{[: #get("subtitle_en")]}],size:22pt,font:latin-serif)}
    let en=a.filter(x=>x.at("name_en",default:"")!="").map(x=>x.name_en)
    if en.len()>0{v(5pt);style(en.join("　"),size:16pt,font:latin-serif)}
    if "abstract-en" in slots{v(6pt);inline-field([Abstract: ],slots.at("abstract-en"))}
    if meta.at("keywords_en_list",default:()).len()>0{v(4pt);inline-field([Key Words: ],meta.keywords_en_list.join("; "))}
  }
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  oni-run-in-headings(slots.at("body",default:[]), levels:(4,))
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if "appendix" in slots{
    render-appendix(slots.appendix,flow:x=>oni-run-in-headings(x,levels:(4,)))
  }
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual", default: none)
  if bib.len()>0 or manual not in (none,[],[ ]){
    heading(numbering:none)[参考文献]
    if manual not in (none,[],[ ]){set text(font:zh-fangsong+latin-serif,size:7.5pt);set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt);manual}
    for (i,e) in bib.enumerate(){
      block(width:100%,below:4pt,{
        set text(font:if e.lang=="zh"{zh-fangsong+latin-serif}else{latin-serif},size:7.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        [\[#(i+1)\] #e.body]
      })
    }
  }
  if not meta.is_blind{
    if "biography" in slots{heading(numbering:none)[作者简介];slots.biography}
    else if get("biography")!=""{heading(numbering:none)[作者简介];get("biography")}
  }
}
