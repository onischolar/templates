#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let no(u)=str(units.position(x=>x==u)+1)
  let trans(u)=all.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(no)
    if has(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let entries=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if entries.len()>0{[(#entries.join(if en{[; ]}else{[；]}))]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:23mm,y:24mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.2pt,spacing:7.2pt,justify:true)
  let row(c,at:left,size:10.5pt,font:zh-serif,weight:"regular",gap:6pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,17.7pt - size),spacing:8pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:14pt,font:zh-serif,weight:"bold",gap:10pt,sticky:true)
  if authors.len()>0{
    row(names(),at:center,size:10.5pt,sticky:true)
    row(addresses(),at:center,sticky:true)
  }
  if not meta.is_blind{
    if has(p("received")) or has(p("revised")){
      row([#if has(p("received")){[#strong[收稿日期：]#p("received")]} #if has(p("revised")){[#strong[修返日期：]#p("revised")]}],size:9pt,gap:2pt)
    }
    if has(p("funding")){row([#strong[基金项目：]#p("funding")],size:9pt,gap:2pt)}
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")],size:9pt,gap:2pt)}
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if has(p("correspondence")) or mails.len()>0{
      row([#strong[通信作者：]#p("correspondence") #mails.join("；")],size:9pt,gap:2pt)
    }
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:9pt,gap:2pt)}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],gap:5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}])
  }
  let n(..ns)={
    let a=ns.pos()
    let x=a.last()
    if a.len()==1{[#numbering("一",x)、]}
    else if a.len()==2{[（#numbering("一",x)）]}
    else if a.len()==3{[#x. ]}
    else{[(#x) ]}
  }
  set heading(numbering:n)
  show heading:set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt,justify:false)
  show heading:set block(above:7.2pt,below:7.2pt,sticky:true)
  show heading.where(level:1):it=>context{
    let num=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(width:100%,sticky:true,align(center,text(font:zh-strong,size:14pt,weight:"bold",[#num#it.body])))
  }
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("appendix")){
    {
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
    }
  }
  let refs=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if refs.len()>0 or has(manual){
    block(sticky:true,above:7.2pt,below:5pt,text(font:zh-strong,weight:"bold",size:14pt)[参考文献：])
    if has(manual){render-bib(manual,size:10.5pt,leading:7.2pt); parbreak()}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:0pt),size:10.5pt,leading:7.2pt)
    }else{
      {
        let ordered=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
        render-bib(oni-bib-default(entries:ordered,mode:"hanging",hanging-indent:0pt),size:10.5pt,leading:7.2pt)
      }
    }
  }
  if has(p("title_en")){row(p("title_en"),at:center,size:14pt,font:latin-serif,weight:"bold",gap:10pt,sticky:true)}
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
