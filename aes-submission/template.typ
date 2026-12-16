#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let blind=meta.is_blind
  let aa=if blind {()} else {meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:26mm),header-ascent:12.2pt,header:align(center,text(font:zh-serif,size:9pt,if blind or aa.len()==0 {[《电子学报》新投稿]} else {[《电子学报》内部校阅（非匿名投稿）]})),footer:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:20.7pt,spacing:20.7pt,justify:true)
  show regex("[!-~]{44,}"): s=>s.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:(..ns)=>{let n=ns.pos(); (str(n.first()-1),..n.slice(1).map(str)).join(".")})
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show heading: set par(first-line-indent:0pt,justify:false,leading:5pt)
  show heading.where(level:1): set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:2): set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:3): set text(font:zh-serif,size:10.5pt,weight:"bold")
  set math.equation(numbering:"(1)")
  show math.equation: set text(size:10.5pt)
  show math.equation.where(block:true): set block(above:7pt,below:7pt)
  show figure.where(kind:image): set figure(supplement:[图])
  let fit-art(cap)=im=>layout(sz=>{
    let measured=measure(im,width:sz.width)
    let factor=if measured.height > cap {cap/measured.height} else {1}
    if factor < 1 {scale(x:factor*100%,y:factor*100%,reflow:true,im)} else {im}
  })
  show figure.where(kind:image): f=>{
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
    show image: fit-art(550pt)
    show grid: g=>{show image: fit-art(218pt);g}
    f
  }

  show figure.where(kind:table): set figure(supplement:[表])
  show figure.caption: set text(size:7.5pt,weight:"regular")
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
  show figure.caption: cap=>align(center,{context [#if cap.numbering != none { [#cap.supplement#cap.counter.display(cap.numbering)#h(.75em)] }#cap.body]})
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table): f=>{show figure.caption: set text(font:zh-sans);f}
  show table: set text(size:7.5pt)
  show table: set align(center)
  show table: set par(first-line-indent:0pt,leading:4.5pt,spacing:5pt,justify:false)
  set table(inset:(x:4pt,y:4pt),stroke:(x,y)=>(top:if y < 2 { .5pt },bottom:none))
  show table: t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): oni-raw-block
  set footnote.entry(clearance:12pt,gap:4pt,separator:line(length:35mm,stroke:.5pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
  let cn=("theorem":"定理", "lemma":"引理", "proposition":"命题", "corollary":"推论", "definition":"定义", "example":"例", "remark":"注", "proof":"证明", "algorithm":"算法")
  show figure: f=>if cn.keys().contains(f.kind) {
    let k=f.kind
    let en=upper(k.first())+k.slice(1)
    show regex(en): _=>cn.at(k)
    set text(size:if k=="algorithm" {7.5pt} else {10.5pt})
    set align(left)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4pt)
    f
  } else {f}
  show figure.where(kind:"proof"): f=>{
    let p=f.body.body.at("child",default:none)
    if p==none {f} else {
      let run=p.children
      block(width:100%,{
        set align(left)
        set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
        [#text(font:zh-sans,weight:"bold")[证明]#h(1em)#run.slice(3,-3).join()]
        align(right,[证毕])
      })
    }
  }
  let labelled(k,title,eng:false)=if k in slots {
    block({set text(size:9pt,font:if eng {latin-serif} else {zh-serif},lang:if eng {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:22.2pt,spacing:8pt)
      [#h(18pt)#strong(title)#h(.65em)#slots.at(k)]
    })
  }
  let tags(title,ks,eng:false)=if ks.len() > 0 {
    block({set text(size:9pt,font:if eng {latin-serif} else {zh-serif})
      set par(first-line-indent:0pt,leading:9pt)
      [#h(18pt)#strong(title)#h(.65em)#ks.join(if eng {"; "} else {"；"})]
    })
  }
  let field(k,n)=if meta.at(k,default:"")!="" {
    block({set text(size:9pt);set par(first-line-indent:0pt)
      [#h(18pt)#strong(n)#meta.at(k)]
    })
  }
  align(center,block(above:22pt,below:12pt,sticky:true,text(size:22pt,weight:"bold",meta.title)))
  if aa.len() > 0 {
    align(center,block(above:8pt,below:2pt,text(size:11pt,aa.map(a=>a.name).join("，"))))
    for a in aa {if a.affiliation!="" {align(center,block(text(size:9pt,a.affiliation)))}}
  }
  labelled("abstract",[摘 要：])
  tags([关键词：],meta.keywords_list)
  field("clc",[中图分类号：]);field("document_code",[文献标识码：]);field("article_number",[文章编号：])
  if not blind {field("doi",[DOI：])}
  let et=meta.at("title_en",default:"")
  if et!="" {align(center,block(above:12pt,below:5pt,sticky:true,text(font:latin-serif,size:14pt,weight:"bold",et)))}
  labelled("abstract-en",[Abstract],eng:true)
  tags([Key words],meta.keywords_en_list,eng:true)
  v(12pt)
  slots.body
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:3pt)
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    counter(heading).update(0);set heading(numbering:"A.1");slots.appendix
  }
  if "competing-interests" in slots {heading(numbering:none)[利益冲突声明];slots.at("competing-interests")}
  if "innovation" in slots {heading(numbering:none)[创新说明：];slots.at("innovation")}
  if not blind and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
}
