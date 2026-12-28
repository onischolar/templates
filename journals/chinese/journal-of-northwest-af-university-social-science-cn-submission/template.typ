#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let p(x)=x not in (none,[],(),"")
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>p(u.name))
  let units=all.dedup(key:u=>u.name)
  let num(u)=str(units.position(x=>x.name==u.name)+1)
  let enunit(u)=all.find(x=>x.name==u.name and p(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or p(a.at("name_en",default:""))).map(a=>{
    let idx=a.affiliation_list.filter(u=>p(u.name)).map(num).dedup()
    [#if en{a.name_en}else{a.name}#if units.len()>1 and idx.len()>0{super(idx.join(","))}]
  }).join(if en{", "}else{"，"})
  let addresses(en:false)=units.filter(u=>not en or enunit(u)!=none).map(u=>[
    #if units.len()>1{[#num(u). ]}#if en{enunit(u).name_en}else{u.name}
  ]).join(if en{"; "}else{"；"})
  let row(c,fs:9.7pt,pitch:15.8pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt,sticky:false)=if p(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:24mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:9.7pt,lang:"zh",top-edge:9.7pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.1pt,spacing:6.1pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,gap:2pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:8.25pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let contact=if p(g("corresponding")){g("corresponding")}else{
    corr.map(a=>[#a.name#if p(a.at("email",default:none)){[，#a.email]}]).join("；")
  }
  let notes=(
    if p(g("received_date")){[收稿日期: #g("received_date")]},
    if named and p(g("funding")){[基金项目: #g("funding")]},
    if named and p(g("author_bio")){[作者简介: #g("author_bio")]},
    if named and p(contact){[通信作者: #contact]}
  ).filter(p)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-strong,fs:22.5pt,pitch:27pt,weight:"regular",at:center,above:10pt,below:6pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if p(g("subtitle")){row([——#g("subtitle")],fs:13pt,pitch:19pt,at:center,below:8pt,sticky:true)}
  if authors.len()>0{row(names(),fs:13pt,pitch:19pt,font:zh-kai,at:center,above:3pt,below:5pt,sticky:true)}
  if units.len()>0{row([（#addresses()）],fs:8.25pt,pitch:13pt,at:center,below:7pt,sticky:true)}
  if p(s("abstract")){row([#text(font:zh-strong)[摘 要: ]#s("abstract")],fs:8.25pt,pitch:13.8pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词: ]#meta.keywords_list.join("；")],fs:8.25pt,pitch:13.8pt,font:zh-kai)}
  if p(g("clc")) or p(g("document_code")){
    row([#if p(g("clc")){[中图分类号: #g("clc")　]}#if p(g("document_code")){[文献标志码: #g("document_code")]}],fs:8.25pt,pitch:13.8pt)
  }
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:19.4pt))
  show heading.where(level:3):set block(inset:(left:19.4pt))
  show heading.where(level:4):set block(inset:(left:19.4pt))
  set math.equation(numbering:"(1)",supplement:[式])
  show figure:set block(above:8pt,below:8pt)
  set figure(gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.25pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:center+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:8.25pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if p(s("body")){
    show heading.where(level:1):h=>if h.numbering!=none and h.body in ([引言],[前言],[绪论],[Introduction]){
      counter(heading).update(0)
      heading(level:1,numbering:none,h.body)
    }else{h}
    s("body")
  }
  if p(s("appendix")){{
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
        run.join()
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
  if named and p(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if p(s("bibliography")){
    block(sticky:true,row([参考文献],fs:10pt,pitch:15.8pt,font:zh-strong,above:7pt))
    render-bib(s("bibliography"),size:8.25pt,leading:7.55pt)
  }
  if p(g("title_en")){row(g("title_en"),fs:14pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:10pt,below:5pt,sticky:true)}
  if authors.any(a=>p(a.at("name_en",default:""))){row(names(en:true),fs:10pt,pitch:15pt,font:latin-serif,at:center,sticky:true)}
  if units.any(u=>enunit(u)!=none){row([(#addresses(en:true))],fs:8.25pt,pitch:14pt,font:latin-serif,at:center,below:5pt)}
  if p(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:9.7pt,pitch:15.8pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if p(s("other")){s("other")}
}
