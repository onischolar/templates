#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i > 0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  let en-unit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let people(en:false)=authors.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(name) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$"))!=none{name=a.name}
    let ix=a.at("affiliation_list",default:()).map(u=>names.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(name){[#name#if names.len()>1 and ix.len()>0{super(ix.join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=names.enumerate().filter(((i,n))=>not en or en-unit(n)!=none).map(((i,n))=>{
    let val=if en{en-unit(n).name_en}else{n}
    if names.len()>1{[#(i+1). #val]}else{val}
  }).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote(numbering:n=>if n <= 50{numbering("①",n)}else{[(#n)]})
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,space:5pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
      align(pos,c)
    })
  }
  let abstract-row(c)=if has(c){
    block(width:100%,inset:(x:18pt),above:4pt,below:4pt,{
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      h(18pt)
      c
    })
  }
  row(meta.title,face:zh-strong,size:22pt,weight:"bold",pos:center,space:10pt,sticky:true)
  if has(people()){row(people(),face:zh-kai,size:14pt,pos:center,space:8pt)}
  if has(address()){row([（#address()）],size:9pt,pos:center)}
  if has(s("abstract")){abstract-row([#text(font:zh-strong,weight:"bold")[\[摘要\]]#s("abstract")])}
  if meta.keywords_list.len()>0{abstract-row([#text(font:zh-strong,weight:"bold")[\[关键词\]]#meta.keywords_list.join("；")])}
  if has(m("clc")) or has(m("document_code")){
    abstract-row([#if has(m("clc")){[#text(font:zh-strong,weight:"bold")[\[中图分类号\]]#m("clc")]}#if has(m("document_code")){h(1em);[#text(font:zh-strong,weight:"bold")[\[文献标志码\]]#m("document_code")]}])
  }
  let notices=if signed{(
    if has(m("funding")){("基金项目",m("funding"))},
    if has(m("author_bio")){("作者简介",m("author_bio"))},
    if has(m("corresponding_author")){("通信作者",m("corresponding_author"))},
    if has(m("contact")){("联系方式",m("contact"))},
    if authors.any(a=>has(a.at("email",default:""))){("电子邮箱",authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email]).join("；"))},
  ).filter(has)}else{()}
  let notice-block={
    set text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    for n in notices{
      grid(columns:(48pt,1fr),column-gutter:3pt,align:left+top,text(font:zh-strong,weight:"bold")[\[#n.at(0)\]],n.at(1))
    }
  }
  if notices.len()>0{context{
    if measure(notice-block,width:160mm).height < 96pt{
      place(bottom,float:true,clearance:7pt,block(width:100%,inset:(left:18pt),notice-block))
    }else{block(width:100%,inset:(left:18pt),notice-block)}
  }}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","（1）","a.").at(calc.min(ns.len() - 1,4)),ns.last())
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:2):it=>pad(left:21pt,it)
  show heading.where(level:3):it=>pad(left:21pt,it)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9pt)
  show table:tab=>{
    show strong:set text(font:zh-strong,weight:"bold")
    tab
  }
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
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
  if signed and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")){
    row([参考文献],size:12pt,weight:"regular",space:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(m("title_en"),face:latin-serif,size:16pt,weight:"bold",pos:center,space:10pt,sticky:true)
    if has(people(en:true)){row(people(en:true),face:latin-serif,size:10.5pt,pos:center)}
    if has(address(en:true)){row([(#address(en:true))],face:latin-serif,size:7.5pt,pos:center)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
