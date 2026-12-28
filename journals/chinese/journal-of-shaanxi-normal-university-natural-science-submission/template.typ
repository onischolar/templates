#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let figure-layout(p)={
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{6pt}else{0pt},{
      set text(font:zh-sans,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  }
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
    if has(n){[#n#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>0{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:521.65pt,height:736.8pt,margin:(left:56.7pt,right:56.7pt,top:56.7pt,bottom:34pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(15.6pt-size,4pt),spacing:calc.max(15.6pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([收稿日期：#f("received")])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")){info.push([作者简介：#f("author_bio")])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){info.push([通信作者：#contact])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"1")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:22pt,font:zh-sans,bold:true,a:center,sticky:true,space:8pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],font:zh-sans,size:14pt,a:center,sticky:true)}
  row(authorline(),size:12pt,font:zh-fangsong,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:7.5pt,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要：] #s("abstract")],size:9pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：] #meta.keywords_list.join("；")],size:9pt,font:zh-serif)}
  if has(f("clc")) or has(f("document_code")) or has(f("doi")) {
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}#if has(f("doi")){h(2em);[#strong[DOI：]#f("doi")]}],size:9pt)
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:10.5pt,bold:false,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    row([(#eu.join("; "))],font:latin-serif,size:10.5pt,a:center,sticky:true)
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:146mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}

  let hnum(..args) = {
    let n=args.pos()
    if n.len() == 4 {numbering("(1)",n.last())}
    else if n.len() == 5 {numbering("①",n.last())}
    else {n.map(str).join(".")}
  }
  set heading(numbering:hnum)
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:1):set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and it.body in ([引言],[前言],[绪论]){
      counter(heading).update(0)
      block(width:100%,sticky:true,[0  #it.body])
    }else{it}
  }
  show heading.where(level:2):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:4):it=>[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body　]
  show heading.where(level:5):set text(font:zh-serif,size:10.5pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")) {oni-figures(oni-run-in-headings(s("body"),levels:(4,)),translated:(image:[Fig.],table:[Tab.]),layout:figure-layout)}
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
        oni-figures(oni-run-in-headings(appendix-content,levels:(4,)),translated:(image:[Fig.],table:[Tab.]),layout:figure-layout)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:9pt,font:zh-kai)}
  if has(s("bibliography")){
    row([参考文献(References)],font:zh-sans,bold:true,size:10.5pt,a:left,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:2em)
  }
}
