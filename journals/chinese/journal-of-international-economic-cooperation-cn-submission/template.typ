#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures.with(layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:3pt,align(left,parts.note))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten()
  let zh-names=authors.map(a=>a.name).filter(has).join(h(1em))
  let en-names=authors.map(a=>a.at("name_en",default:"")).filter(has).join(", ")
  let en-aff=units.map(u=>u.at("name_en",default:"")).filter(has).dedup().join("; ")
  let zh-aff=units.map(u=>u.name).filter(has).dedup().join("；")
  let contact=authors.filter(a=>a.at("corresponding",default:false)).map(a=>{
    let mail=a.at("email",default:"")
    [#a.name#if has(mail){[，#mail]}]
  }).filter(has).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-fangsong,bold:false,a:left,sticky:false,above:6pt,below:6pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  set footnote.entry(indent:2em,gap:0pt)
  show footnote.entry:set text(font:zh-fangsong,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:true)
  let metadata=not meta.is_blind and (has(zh-aff) or has(p("author_bio")) or has(p("correspondence")) or has(contact) or has(s("acknowledgements")))
  row(meta.title,size:14pt,font:zh-strong,bold:true,a:center,sticky:true,above:10pt,below:8pt)
  if has(zh-names) or metadata{
    row([#zh-names#if metadata{[#footnote(numbering:_=>[],{
      if has(p("author_bio")){p("author_bio");parbreak()}
      if has(zh-aff){[作者单位：#zh-aff] ;parbreak()}
      if has(p("correspondence")) or has(contact){[通讯作者：#if has(p("correspondence")){p("correspondence")}else{contact}];parbreak()}
      if has(s("acknowledgements")){s("acknowledgements")}
    }) ]}],a:center,sticky:true,below:14pt)
  }
  counter(footnote).update(0)
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[内容提要] #s("abstract")],size:10.5pt,above:3pt,below:3pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词] #meta.keywords_list.join("　")],size:10.5pt,above:3pt,below:3pt)}
  if has(p("clc")){row([#text(font:zh-strong,weight:"bold")[中图分类号] #p("clc")],size:10.5pt,above:3pt,below:3pt)}
  if not meta.is_blind and has(p("funding")){row([#text(font:zh-strong,weight:"bold")[基金项目] #p("funding")],size:10.5pt,above:3pt,below:10pt)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-fangsong,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:it=>block(width:100%,sticky:true,align(left,pad(left:2em,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}
    #it.body
  ])))
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-fangsong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:center+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-fangsong,size:10.5pt)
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
  if has(s("bib_manual")){s("bib_manual")}
  row(p("title_en"),font:latin-serif,sticky:true,above:12pt)
  row(en-names,font:latin-serif,sticky:true)
  row(en-aff,font:latin-serif,sticky:true)
  if has(s("abstract-en")){row([Abstract: #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([Keywords: #meta.keywords_en_list.join(", ")],font:latin-serif)}
  if has(p("jel")){row([JEL classification: #p("jel")],font:latin-serif)}
}
