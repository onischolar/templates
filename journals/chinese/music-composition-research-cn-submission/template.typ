#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:6pt,below:6pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(3pt,18pt-size),spacing:6pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-fangsong,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1em,leading:5pt,spacing:5pt,justify:true)
  row(meta.title,size:16pt,font:zh-kai,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],font:zh-fangsong,a:center,sticky:true)}
  if authors.len()>0{row(authors.map(a=>a.name).join(h(1em)),font:zh-fangsong,a:center,sticky:true)}
  if has(s("abstract")){row([#h(2em)摘　要：#s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0{row([#h(2em)关键词：#meta.keywords_list.join("；")],font:zh-kai)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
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
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    if has(s("bibliography")){{set text(font:zh-fangsong);render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:1em)}}
    else{{set text(font:zh-fangsong);render-bib(s("bib_manual"),size:10.5pt,leading:5pt,hanging-indent:1em)}}
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),font:latin-serif,a:center,sticky:true)
    if has(s("abstract-en")){row([Abstract: #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([Keywords: #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if not meta.is_blind{
    if has(p("funding")){row([基金项目：#p("funding")],size:10.5pt,font:zh-fangsong)}
    if has(p("author_bio")){row([作者简介：#p("author_bio")],size:10.5pt,font:zh-fangsong)}
    let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if units.len()>0{row([作者单位：#units.join("；")],size:10.5pt,font:zh-fangsong)}
    if emails.len()>0{row([电子邮箱：#emails.join("；")],size:10.5pt,font:zh-fangsong)}
  }
}
