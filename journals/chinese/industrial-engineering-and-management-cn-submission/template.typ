#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or eng(u)!=none).map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[（#rows.join("；")）]}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:7.5pt,below:7.5pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:16pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),size:12pt,a:center,sticky:true)
  row(addresses(),a:center,sticky:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if not meta.is_blind and (has(p("received")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")){[收稿日期：#p("received")];parbreak()}
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")) or emails.len()>0{[\*通讯作者：#p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){h(2em);[文献标识码：#p("document_code")]}])
  }
  row(p("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  row(names(en:true),font:latin-serif,size:11pt,a:center,sticky:true)
  row(addresses(en:true),font:latin-serif,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show heading:set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.6em)}
    #it.body
  ]))
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  // This journal has no formal appendix; user-supplied extra text is retained within the manuscript.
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
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:6pt,hanging-indent:1em)}
    else{render-bib(s("bib_manual"),size:9pt,leading:6pt,hanging-indent:1em)}
  }
  if has(p("journal_relevance")){
    pagebreak(weak:true)
    row([与本刊研究领域的相关性],size:14pt,font:zh-strong,bold:true,a:center,sticky:true)
    p("journal_relevance")
  }
}
