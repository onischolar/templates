#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name))
  let units=all.dedup(key:u=>u.name)
  let idx(u)=str(units.position(v=>v.name==u)+1)
  let translated(u)=all.find(x=>x.name==u.name and ok(x.at("name_en",default:none)))
  let authors-line(en:false)=authors.filter(a=>not en or ok(a.at("name_en",default:none))).map(a=>{
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>units.any(u=>u.name==x)).dedup().map(idx)
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }).join(if en{", "}else{"，"})
  let unit-line(en:false)=units.filter(u=>not en or translated(u)!=none).map(u=>[
    #if units.len()>1{[#idx(u.name). ]}#if en{translated(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let row(c,size:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,sticky:sticky,above:above,below:if below==none{pitch - size}else{below},align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
      c
    }))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  let correspondence={
    if ok(g("corresponding")){g("corresponding")}
    else{authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if ok(a.at("email",default:none)){[，#a.email]}]).join("；")}
  }
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:7.3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,font:zh-strong,size:18pt,pitch:25pt,weight:"bold",where:center,sticky:true)
  row(authors-line(),font:zh-kai,size:12.9pt,pitch:17pt,where:center,sticky:true)
  if ok(unit-line()){row([( #unit-line() )],size:10.5pt,pitch:16pt,where:center)}
  let abst(en:false)=s(if en{"abstract-en"}else{"abstract"})
  if ok(abst()){row([#strong[摘要：]#abst()],size:10.5pt,pitch:16pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt,pitch:16pt)}
  row(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,weight:"bold",where:center,above:6pt,sticky:true)
  row(authors-line(en:true),font:latin-serif,size:9.71pt,pitch:15.3pt,where:center,sticky:true)
  if ok(unit-line(en:true)){row([( #unit-line(en:true) )],font:latin-serif,size:10.5pt,pitch:16pt,where:center)}
  if ok(abst(en:true)){row([#strong[Abstract:] #abst(en:true)],font:latin-serif,size:10.5pt,pitch:16pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,pitch:16pt)}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if ok(s("appendix")){{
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
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献],font:zh-strong,weight:"bold",size:12pt,pitch:18pt,above:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)
  }
  if named{
    if ok(g("funding")){row([#strong[基金项目：]#g("funding")],size:10.5pt)}
    if ok(g("author_bio")){row([#strong[第一作者简介：]#g("author_bio")],size:10.5pt)}
    if ok(correspondence){row([#strong[通信作者：]#correspondence],size:10.5pt)}
    if ok(g("contact")){row([#strong[联系方式：]#g("contact")],size:10.5pt)}
  }
}
