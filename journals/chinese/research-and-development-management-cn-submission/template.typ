#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-strong,size:9pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(if p.above{left}else{center},p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;note;caps}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:22.5mm,right:22.5mm,top:22.5mm,bottom:25.4mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  if has(f("article_no")){row([文章编号：#f("article_no")],size:10.5pt)}
  if has(f("doi")){row([DOI: #f("doi")],size:10.5pt)}
  row(meta.title,size:22pt,font:zh-strong,bold:true,a:center,sticky:true,space:10pt)
  if has(f("subtitle")){row([——#f("subtitle")],size:16pt,a:center,sticky:true)}
  row(authorline(),size:14pt,font:zh-kai,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{
    for (i,v) in u.enumerate(){row([#if i==0{[(]}#v#if i==u.len()-1{[)]}else{[；]}],a:center,sticky:true)}
  }
  show footnote.entry:set text(size:7.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and ((f("received"),f("revised"),f("funding"),f("author_bio")).any(has)){
    footnote(numbering:_=>[],{
      if has(f("received")) or has(f("revised")){
        [#if has(f("received")){[收稿日期：#f("received")]}#if has(f("revised")){h(2em);[修订日期：#f("revised")]}]
        parbreak()
      }
      if has(f("funding")){[基金项目：#f("funding")];parbreak()}
      if has(f("author_bio")){[作者简介：#f("author_bio")];parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-serif)}
  if has(f("clc")) or has(f("document_code")){
    row([#if has(f("clc")){[#text(font:zh-strong,weight:"bold")[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#text(font:zh-strong,weight:"bold")[文献标识码：]#f("document_code")]}])
  }
  let hnum(..ns)={
    let n=ns.pos()
    numbering("1.1",..n)
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:it=>block(width:100%,above:5.1pt,below:5.1pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.7em)}#it.body])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参 考 文 献],font:zh-strong,bold:true,size:10.5pt,a:center,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:2em)
  }
  row(f("title_en"),font:latin-serif,size:18pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:12pt,bold:true,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    for (i,v) in eu.enumerate(){row([#if i==0{[(]}#emph(v)#if i==eu.len()-1{[)]}else{[;]}],font:latin-serif,a:center,sticky:true)}
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
