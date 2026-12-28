#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-strong,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:8pt)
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
  set page(paper:"a4",margin:(x:66pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.1pt,spacing:7.1pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(17.6pt-size,4pt),spacing:calc.max(17.6pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([#strong[交稿日期：] #f("received")])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")){info.push([#strong[作者简介：] #f("author_bio")])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){info.push([#strong[联系方式：]#contact])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"(1)")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:22.5pt,font:zh-serif,bold:true,a:center,sticky:true,space:10pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:14pt,a:center,sticky:true)}
  row(authorline(),size:10.5pt,font:zh-kai,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:8.8pt,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){pad(x:25pt,row([#text(font:zh-sans,weight:"bold")[摘要：] #s("abstract")],size:10.3pt,font:zh-kai))}
  if meta.keywords_list.len()>0{pad(x:25pt,row([#text(font:zh-sans,weight:"bold")[关键词：] #meta.keywords_list.join("；")],size:10.3pt,font:zh-kai))}
  if has(f("clc")) or has(f("document_code")) {
    pad(x:25pt,row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}],size:9pt))
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("①",n.last())}
    else if n.len()==5{numbering("1)",n.last())}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-sans,size:11.8pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-sans,size:10.3pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:7.1pt,below:7.1pt,sticky:true,{
    align(if it.level==1{center}else{left},pad(left:if it.level==1{0pt}else{21pt},[#if it.numbering!=none{counter(heading).display(it.numbering);h(.3em)}#it.body]))
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(1em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,font:zh-kai)}
  if has(s("bibliography")){
    v(8pt)
    row([参考文献],font:zh-sans,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:8.8pt,leading:6pt,hanging-indent:2em)
  }
  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:11pt,bold:true,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    for (i,v) in eu.enumerate(){row([#if i==0{[(]}#emph(v)#if i==eu.len()-1{[)]}else{[;]}],font:latin-serif,a:center,sticky:true)}
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:150mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.3pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
