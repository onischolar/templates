#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed {meta.authors}else{()}
  let affs=people.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,leading:6pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if people.len()>0 {row(people.map(a=>a.name).join("　"),where:center,below:12pt)}
  if has(slot("abstract")) {row([#strong[［摘　要］]#slot("abstract")],size:11pt,leading:5.5pt)}
  if meta.keywords_list.len()>0 {row([#strong[［关键词］]#meta.keywords_list.join("；")],size:11pt,leading:5.5pt)}
  if has(p("clc")) or has(p("document_code")) or has(p("article_number")) {
    row([#if has(p("clc")) {[#strong[［中图分类号］]#p("clc")#h(1em)]}
      #if has(p("document_code")) {[#strong[［文献标识码］]#p("document_code")#h(1em)]}
      #if has(p("article_number")) {[#strong[［文章编号］]#p("article_number")]}],size:10.5pt,leading:5.25pt)
  }
  if signed and has(p("funding")) {row([#strong[［基金项目］]#p("funding")],size:10.5pt,leading:5.25pt)}
  if signed and (has(p("author_bio")) or affs.len()>0) {row([#strong[［作者简介］]#if has(p("author_bio")){p("author_bio")}#if affs.len()>0 {[#h(1em)#affs.join("；")]}],size:10.5pt,leading:5.25pt)}
  if signed and has(p("received")) {row([#strong[［收稿日期］]#p("received")],size:10.5pt,leading:5.25pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("(1)",n.last())}
  },supplement:[节])
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  set footnote(numbering:n=>if n <= 20 {str.from-unicode(0x245f+n)}else{str(n)})
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slot("body")
  if signed and has(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
  if has(slot("appendix")) {
    let appendix-content = slot("appendix")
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
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    row([［参考文献］],size:11pt,font:zh-strong,weight:"bold",above:12pt,below:6pt)
    render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")) {row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:12pt,below:6pt)}
    let ens=people.map(a=>a.at("name_en",default:none)).filter(has)
    if ens.len()>0 {row(ens.join("  "),font:latin-serif,where:center,below:6pt)}
    if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:11pt,leading:5.5pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt,leading:5.5pt)}
  }
  if has(p("word_count")) {row([［全文字数：］#p("word_count")],size:11pt,above:12pt)}
  if has(p("self_evaluation")) {
    row([作者对文章的自我评价],font:zh-strong,weight:"bold",above:12pt,below:6pt)
    p("self_evaluation")
  }
}
