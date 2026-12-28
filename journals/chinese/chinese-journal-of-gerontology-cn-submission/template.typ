#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let explicit-correspondence=authors.any(a=>a.at("corresponding",default:false))
  let en-authors=authors.slice(0,calc.min(3,authors.len()))
  let names(en:false)=(if en{en-authors}else{authors}).enumerate().map(((i,a))=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not en or eng(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false) or (not explicit-correspondence and i==0){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let aff(en:false)={
    let selected=if en{en-authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).dedup()}else{units}
    let rows=units.filter(u=>u in selected and (not en or eng(u)!=none)).map(u=>[#if units.len()>1{[#id(u). ]}#if en{eng(u).name_en}else{u}])
    if rows.len()>0{if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]}}
  }
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,above:5.25pt,below:5.25pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),a:center,sticky:units.len()>0)
  row(aff(),size:11pt,a:center,sticky:true)
  if not meta.is_blind and (has(p("author_bio")) or has(p("correspondence")) or has(p("funding")) or has(p("contact")) or emails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("author_bio")){[第一作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")){[通信作者：#p("correspondence")];parbreak()}
      if has(p("contact")){[联系方式：#p("contact")];parbreak()}
      if emails.len()>0{[电子邮箱：#emails.join("；")];parbreak()}
      if has(p("funding")){[基金项目：#p("funding")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("clc")) and has(p("document_code")){h(2em)}#if has(p("document_code")){[文献标识码：#p("document_code")]}],size:9pt)}
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:left,sticky:true)
  row(names(en:true),font:latin-serif,a:left,sticky:true)
  row(aff(en:true),size:9pt,font:latin-serif,a:left,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading:set align(left)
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
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(p(if meta.is_blind{"anonymous_ethics"}else{"ethics"})){row([#strong[伦理声明：]#p(if meta.is_blind{"anonymous_ethics"}else{"ethics"})])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    if has(s("bib_manual")){s("bib_manual"); parbreak()}
    {
      let entries=slots.at("bib_entries",default:())
      if entries.len()>0{
        let bare=entries.enumerate().map(((i,e))=>(..e,label:[#(i+1)]))
        render-bib(oni-bib-default(mode:"hanging",entries:bare),size:10.5pt,leading:5pt,hanging-indent:1.5em)
      }
    }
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
}
