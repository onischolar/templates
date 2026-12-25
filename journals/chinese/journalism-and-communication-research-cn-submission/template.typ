#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let roman=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let nums=("一、","（一）","1．","（1）")
  let headline(body,size,weight:"bold")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(body,font:hei,size:size,weight:weight)
  }))
  let field(k,b)=block(width:100%,{
    set par(first-line-indent:0pt,justify:true,leading:7pt,spacing:7pt)
    [#text(k,font:hei,weight:"bold")#b]
  })
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,gap:3pt,clearance:6pt)
  show footnote.entry:set text(font:roman,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show footnote.entry:n=>context {
    let loc=n.note.location()
    block(width:100%,[
      #link(loc,numbering("①",..counter(footnote).at(loc)))#h(.7em)#n.note.body
    ])
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:25.4mm,y:26mm),numbering:none,footer:none,
    header:context counter(footnote).update(0))
  set text(font:roman,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    numbering(nums.at(calc.min(ns.len(),4)-1),ns.last())
  })
  show heading:set text(font:hei,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:4):set text(font:roman,weight:"regular")
  set figure(gap:5pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:image):set figure(supplement:[图])
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:center)
  show table:set text(size:9.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:t=>{
    let header=t.children.at(0,default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,
        table.header(table.hline(stroke:1pt),..header.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  show figure.where(kind:table):f=>layout(area=>{
    let single-page=measure(f,width:area.width).height<=245mm
    if single-page{block(breakable:false,f)}else{f}
  })
  set math.equation(numbering:"（1）",number-align:right)
  headline(meta.title,18pt)
  if g("subtitle")!=""{v(4pt);headline([——#g("subtitle")],13pt,weight:"regular")}
  if names.len()>0{
    v(7pt);headline(names.map(n=>box(n)).join([　]),11pt,weight:"regular")
  }
  if "abstract" in slots{v(8pt);field([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  let targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  let flatten(x)={
    if x.func()==footnote{flatten(x.body)}
    else if x.func()==link and x.dest in targets{flatten(x.body)}
    else if x.func()==[].func(){x.children.map(flatten).join()}
    else if x.func()==par{par(flatten(x.body))}
    else{x}
  }
  let prepare(x)={
    if x.func()==footnote{footnote(flatten(x.body))}
    else if x.func()==[].func(){x.children.map(prepare).join()}
    else if x.func()==par{par(prepare(x.body))}
    else{x}
  }
  show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
  prepare(slots.body)
  if "appendix" in slots{heading(numbering:none)[附录];prepare(slots.appendix)}
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if "abstract-en" in slots or g("title_en")!=""{
    v(10pt)
    if g("title_en")!=""{align(center,text(font:latin-serif,size:12pt,weight:"bold",g("title_en")));v(5pt)}
    if "abstract-en" in slots{field([Abstract: ],slots.at("abstract-en"))}
    if meta.at("keywords_en_list",default:()).len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if not meta.is_blind{
    if "acknowledgements" in slots{v(8pt);field([致谢：],slots.acknowledgements)}
    if g("funding")!=""{field([基金项目：],g("funding"))}
  }
}
