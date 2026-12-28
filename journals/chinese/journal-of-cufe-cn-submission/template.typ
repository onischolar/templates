#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pitch=15.6pt
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,pitch - size),spacing:5.1pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:56.7pt,bottom:63.8pt,left:85.05pt,right:70.8pt),
    numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let fc=counter(footnote)
  let circ(n)=if n<=50{numbering("①",n)}else{str(n)}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
  }
  set footnote.entry(indent:0pt,clearance:12pt,gap:4pt,separator:line(length:35mm,stroke:.4pt))
  row(meta.title,font:zh-serif,size:18pt,weight:"bold",pos:center,above:8pt,below:8pt,sticky:true)
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:18pt,weight:"bold",pos:center,below:8pt,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),size:12pt,pos:center,below:4pt)
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{row(en.join("    "),font:latin-serif,size:12pt,pos:center,below:8pt)}
  }
  if has(s("abstract")){row([#strong[［摘要］]#s("abstract")],below:4pt)}
  let fields=(("中图分类号","classification"),("文献标识码","document_code"),("文章编号","article_number"))
    .filter(x=>has(g(x.last()))).map(x=>[#strong[#("［"+x.first()+"］")]#g(x.last())])
  if fields.len()>0{row(fields.join([　]),below:4pt)}
  if meta.keywords_list.len()>0{row([#strong[［关键词］]#meta.keywords_list.join("　")],below:4pt)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,below:4pt)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Key Words: ]#meta.keywords_en_list.join("    ")],font:latin-serif,below:6pt)
  }
  if named and authors.len()>0{
    if has(g("received_date")){row([#strong[【收稿日期】]#g("received_date")],size:9pt,above:6pt)}
    let bio=authors.map(a=>{
      let u=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let mail=a.at("email",default:"")
      [#a.name#if u.len()>0{[，#u.join("；")]}#if has(mail){[，#mail]}]
    }).join([；])
    if has(g("author_bio")){row([#strong[【作者简介】]#g("author_bio")],size:9pt)}
    if has(bio){row([#strong[【作者单位及联系信息】]#bio],size:9pt)}
    if has(g("contact_details")){row(g("contact_details"),size:9pt)}
    if has(g("funding")){row([#strong[【基金项目】]#g("funding")],size:9pt)}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:9pt)}
    if has(s("body")){pagebreak(weak:true)}
  }
  let hn(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  }
  set heading(numbering:hn)
  show heading:set text(font:zh-serif,weight:"bold",size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading:set block(sticky:true,above:6pt,below:5.1pt,inset:(left:2em))
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if has(s("body")){s("body")}
  if has(s("appendix")){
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
  if has(s("bibliography")){
    row([参考文献],font:zh-serif,weight:"bold",above:8pt,below:5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.1pt)
  }
}
