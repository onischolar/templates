#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let aa=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let full(v)=v!=none and v!=""
  let opts=aa.map(a=>a.affiliation_list).flatten()
  let units=opts.map(u=>u.name).filter(full).dedup()
  let pick(u,en)={
    if not en {u}
    else {let t=opts.find(x=>x.name==u and full(x.at("name_en",default:none)));if t!=none {t.name_en}}
  }
  let tx(content,sz:10.5pt,font:latin-serif.slice(0,2)+zh-serif,weight:"regular",g:15.6pt,indent:0pt,lang:"zh",style:"normal",just:false)={
    set text(font:font,size:sz,weight:weight,lang:lang,style:style,top-edge:sz,bottom-edge:0pt)
    set par(leading:g - sz,spacing:g - sz,first-line-indent:(amount:indent,all:true),justify:just)
    content
  }
  let cen(body,space:0pt)=block(width:100%,sticky:true,below:space,align(center,body))
  let byline(en:false)={
    let k=if en {"name_en"}else{"name"}
    let n=aa.filter(a=>full(a.at(k,default:none)))
    let uv=units.filter(u=>full(pick(u,en)))
    if n.len()>0 {
      cen(tx(n.map(a=>{
        let marks=a.affiliation_list.map(x=>x.name).filter(u=>u in uv).dedup()
        [#a.at(k)#if marks.len()>0 {super(marks.map(u=>str(units.position(x=>x==u)+1)).join(","))}]
      }).join(if en {", "}else{"　"}),sz:if en {10.5pt}else{14pt},font:if en {latin-serif}else{zh-sans},lang:if en {"en"}else{"zh"},style:if en {"italic"}else{"normal"},g:18pt),space:if en {3pt}else{13pt})
      for u in uv {
        cen(tx([#(units.position(x=>x==u)+1) #pick(u,en)],sz:7.5pt,font:if en {latin-serif}else{zh-serif},lang:if en {"en"}else{"zh"},g:16pt),space:8.5pt)
      }
    }
  }
  let kv(title,content,sz:9pt,en:false,kw:false)=if full(content) {
    block(width:100%,breakable:true,below:4pt,tx([
      #text(font:if en {latin-serif}else{zh-sans},weight:"bold",title)#content
    ],font:if kw and en {latin-sans}else if en {latin-serif}else{zh-serif},sz:sz,g:16pt,lang:if en {"en"}else{"zh"}))
  }
  set page(columns:2,paper:"a4",margin:(x:16mm,y:20mm),header:none,footer:none)
  set document(title:meta.title,author:aa.map(a=>a.name))
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:7pt,below:3pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  set footnote.entry(indent:0pt,separator:line(length:85pt,stroke:.45pt))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt)
  set table(stroke:none,inset:(x:3.7pt,y:2.3pt),align:center)
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt)
  show table:t=>{
    let hd=t.children.first()
    if hd.func()==table.header and not t.children.any(c=>c.func() in (table.hline,table.vline)) {
      table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(7.5pt))
  show figure.caption:set text(font:latin-serif.slice(0,2)+zh-serif,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(kind:table):it=>block(sticky:true,it)
  set columns(gutter:21.25pt)
  place(top,scope:"parent",float:true,clearance:0pt,{
    pad(x:-6mm,{
  if named and (full(val("doi")) or full(val("article_id"))) {
    let make(k,t)=if full(val(k)) {tx([#strong(t)#val(k)],sz:9pt,g:17pt)}
    v(8pt,weak:false)
    block(width:100%,below:if full(val("doi")) and full(val("article_id")) {24.5pt}else{16pt},
      grid(columns:(41.5%,1fr),make("doi",[DOI: ]),make("article_id",[文章编号：])))
  }
  block(width:100%,sticky:true,above:4pt,below:23pt,inset:(left:26.55pt),
    tx(meta.title,sz:18pt,font:zh-sans,weight:"bold",g:25pt))
  byline()

  if full(val("title_en")) {v(6pt);cen(tx(val("title_en"),sz:14pt,font:latin-serif,g:18pt,lang:"en"),space:4pt)}
  if full(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {byline(en:true)}
  if "abstract" in slots or "abstract-en" in slots or meta.keywords_list.len()+meta.keywords_en_list.len()>0 or full(val("clc")) or full(val("document_code")) {
    v(8pt)
    columns(2,gutter:21.25pt,{
      kv([摘#h(4.5pt)要：],slots.at("abstract",default:none))
      if meta.keywords_list.len()>0 {kv([关键词：],meta.keywords_list.join("；"))}
      kv([中图法分类号：],val("clc"))
      kv([文献标识码：],val("document_code"))
      kv([Abstract: ],slots.at("abstract-en",default:none),en:true)
      if meta.keywords_en_list.len()>0 {kv([Keywords: ],meta.keywords_en_list.join("; "),en:true,kw:true)}
    })
  }
    })
  })
  if named and full(val("funding")){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
   line(length:85pt,stroke:.45pt);v(4pt)
   [#text(font:zh-sans,weight:"bold",[项目资助：])#val("funding")]
  }))}
 {
    show:tx.with(indent:21pt,just:true)
    slots.body
    if named and "acknowledgements" in slots {kv([致谢：],slots.acknowledgements)}
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:9pt,below:4pt,tx([参考文献],sz:10.5pt,font:zh-sans,weight:"bold"))
      set text(font:latin-serif.slice(0,2)+zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      ({render-bib((slots.at("bib_manual", default: none)), leading:6.6pt, entry-spacing:6.6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6.6pt,entry-spacing:6.6pt)}})
    }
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
    if "appendix" in slots {
      render-appendix(slots.appendix)
    }
    if named {
      kv([收稿日期：],val("received_date"))
      kv([第一作者：],val("first_author_bio"))
      kv([通讯作者：],val("corresponding_author_bio"))
    }
  }
}
