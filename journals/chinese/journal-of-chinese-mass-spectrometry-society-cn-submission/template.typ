#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(none,"续表","续表"))
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(a=>a.name==u and has(a.at("name_en",default:"")))
  let names(trans:false)=authors.enumerate().map(((i,a))=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not trans or english(u)!=none)).dedup().map(id)
    let mark=if i==0{"†"}else if a.at("corresponding",default:false){"*"}else{""}
    if has(n){[#n#if (units.len()>1 and ids.len()>0) or mark!=""{super(ids.join(",")+mark)}]}
  }).filter(has).join(if trans{", "}else{"，"})
  let addresses(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>{
    [#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}]
  })
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  let bsize=10.5pt
  let baseline=31.2pt
  let lead=baseline - bsize
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),numbering:"1",number-align:right)
  set text(font:zh-serif,size:bsize,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:bsize,font:zh-serif,bold:false,a:left,sticky:false,base:31.2pt,gap:6pt)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,base - size),spacing:calc.max(3pt,base - size),justify:a==left)
      align(a,c)
    })
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,size:14pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),font:zh-fangsong,size:14pt,a:center,sticky:units.len()>0)
  let addr=addresses()
  if addr.len()>0{row([（#addr.join([； #linebreak()])）],size:7.5pt,a:center,sticky:true,base:15.6pt,gap:2pt)}
  if not meta.is_blind and ((p("author_bio"),p("correspondence"),p("funding")).any(has) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[† 作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[通讯作者：#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(p("clc")){row([#text(font:zh-strong)[中图分类号：]#p("clc")],size:9pt)}
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true,base:15.6pt)
  row(names(trans:true),size:12pt,font:latin-serif,a:center,sticky:true,base:15.6pt)
  let eaddr=addresses(trans:true)
  if eaddr.len()>0{row([(#eaddr.join([; #linebreak()]))],size:7.5pt,font:latin-serif,a:center,sticky:true,base:15.6pt,gap:2pt)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif,base:15.6pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,base:15.6pt)}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()>3{numbering("(1)",nums.last())}else{numbering("1.1",..nums)}
  })
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:bsize,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):it=>{
    if it.body in ([引言],[前言]){counter(heading).update(0)}
    else{block(width:100%,above:baseline,below:lead,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])}
  }
  show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])
  show heading.where(level:3):it=>[#text(font:zh-serif,size:bsize,weight:"regular")[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body]#h(1em)]
  show heading.where(level:4):it=>[#text(font:zh-serif,size:bsize,weight:"regular")[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body]#h(1em)]
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
  set figure.caption(separator:h(1em))
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(size:7.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-strong,bold:true,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:2em)
  }
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        oni-run-in-headings(run.join(),levels:(3,4,5))
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
