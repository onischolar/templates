#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten().map(u => u.name).dedup()
  let unit-en(n) = authors.map(a => a.affiliation_list).flatten().find(u => u.name == n and u.at("name_en", default:"") != "")
  let face = zh-serif + latin-serif
  let pitch = 13.6pt
  let lead = pitch - 10.5pt
  set document(title:meta.title, author:authors.map(a => a.name))
  set page(paper:"a4", margin:(x:31.75mm, y:25.4mm), numbering:"1", header:none, footer-descent: 0.31in)
  set text(font:face, size:10.5pt, lang:"zh", top-edge:10.5pt, bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em, all:true), leading:lead, spacing:lead, justify:true)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt, leading:lead, spacing:lead)
  set footnote.entry(clearance:8pt)
  let line-block(c, where:left, english:false, bold:false) = {
    let gap=if english {1.55pt} else {lead}
    block(width:100%, above:gap, below:gap, sticky:true, align(where, {
      set par(first-line-indent:0pt, leading:gap, spacing:gap, justify:false)
      text(font:if english {latin-serif} else {face}, weight:if bold {"bold"} else {"regular"}, c)
    }))
  }
  let names(english:false) = authors.filter(a => not english or a.at("name_en",default:"") != "").map(a => [
    #if english {a.name_en} else {a.name}
    #if units.len() > 1 {
      super(a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup().join(","))
    }
  ]).join(if english {[, ]} else {[，]})
  let affiliation-line(english:false) = units.enumerate().filter(((i,n))=>not english or unit-en(n)!=none).map(((i,n))=>[
    #if units.len()>1 {[#(i+1). ]}#if english {unit-en(n).name_en} else {n}
  ]).join(if english {[; ]} else {[；]})
  if authors.len()>0 {
    line-block([● #names()])
    if units.len()>0 {line-block([（#affiliation-line()）])}
  }
  line-block([
    #meta.title
    #if not meta.is_blind and g("funding") != "" {footnote(numbering:_=>"*",g("funding"))}
  ], bold:true)
  if not meta.is_blind and g("funding")!="" {counter(footnote).update(0)}
  let field(label,c,indent:0pt,gap:lead)=block(width:100%,above:gap,below:gap,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    [#h(indent)#strong(label)#c]
  })
  if s("abstract")!=[] {field([摘　要：],s("abstract"),indent:2em)}
  if meta.keywords_list.len()>0 {field([关键词：],meta.keywords_list.join("；"),indent:2em)}
  if g("title_en")!="" {
    line-block(g("title_en"),where:center,english:true,bold:true)
    if authors.any(a=>a.at("name_en",default:"")!="") {line-block(names(english:true),where:center,english:true)}
    if units.any(n=>unit-en(n)!=none) {line-block([(#affiliation-line(english:true))],where:center,english:true)}
  }
  {
    set text(font:latin-serif+zh-serif,lang:"en",size:10.5pt)
    if s("abstract-en")!=[] {field([Abstract: ],s("abstract-en"),indent:2em,gap:1.55pt)}
    if meta.keywords_en_list.len()>0 {field([Keywords: ],meta.keywords_en_list.join("; "),indent:2em,gap:1.55pt)}
  }
  let body=s("body")
  let first-heading=body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)
  let intro=first-heading!=none and first-heading.body==[引言]
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if intro {ns.at(0)=ns.first()-1}
    if ns.len()<=3 {numbering("1.1",..ns)} else {numbering("（1）",ns.last())}
  })
  show heading:set text(font:face,weight:"bold",size:10.5pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead)
  set figure(gap:lead)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  show figure.caption: c => block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    c
  }))
  show figure.where(kind:table): f => context {
    let parts = f.body.fields().at("children",default:(f.body,))
    let t = parts.first()
    if f.caption == none or t.func()!=table {f}
    else {
      let tail = parts.slice(1).join()
      let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation = {
        show block: x => if x.body.func()!=align {[Tab.#num #x.body]}
        tail
      }
      let notes = {
        show block: x => if x.body.func()==align {x}
        tail
      }
      block(width:100%,above:pitch,below:pitch,breakable:measure(t).height>620pt,{
        block(width:100%,above:0pt,below:lead,sticky:true,{
          f.caption
          translation
        })
        t
        notes
      })
    }
  }
  set table(stroke:(_,y)=>(top:if y==0 {0.9pt} else {none},bottom:if y==0 {0.5pt} else {none}),inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show table:set text(size:10.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if s("appendix")!=[] {
    let appendix-content = s("appendix")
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and s("acknowledgements")!=[] {heading(numbering:none)[致谢];s("acknowledgements")}
  if s("bibliography") not in (none,[]) or slots.at("bib_entries",default:()).len()>0 {
    align(center,heading(numbering:none)[参考文献])
    render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)
  }
  if not meta.is_blind {
    if g("author_bio")!="" {field([作者简介：],g("author_bio"))}
    if g("contributions")!="" {field([作者贡献声明：],g("contributions"))}
    let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
    if emails.len()>0 {field([电子邮箱：],emails.join("；"))}
    if g("contact_phone")!="" {field([联系电话：],g("contact_phone"))}
  }
}
