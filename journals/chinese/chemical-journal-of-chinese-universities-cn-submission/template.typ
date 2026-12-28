#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let names=if signed {meta.authors}else{()}
  let all-units=names.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(a=>a.name).filter(has).dedup()
  let people(en:false)=names.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let institutes(en:false)=units.enumerate().map(((i,u))=>{
    let e=all-units.find(a=>a.name==u and has(a.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and e!=none {e.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:names.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,font:zh-serif,size:12pt,weight:"regular",where:left,sticky:false,above:0pt,below:6pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true)
  if names.len()>0 {line(people(),where:center,sticky:true)}
  if units.len()>0 {line([（#institutes()）],size:10.5pt,where:center)}
  if m("article_type")!="communication" and has(s("abstract")) {line([#strong[摘要]　#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {line([#strong[关键词]　#meta.keywords_list.join("；")],size:10.5pt)}
  if has(m("classification")) {line([中图分类号　#m("classification")],size:10.5pt)}
  if signed and (has(m("corresponding_bio")) or has(m("funding"))) {
    footnote(numbering:n=>[\*],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      if has(m("corresponding_bio")) {[联系人简介：#m("corresponding_bio")];parbreak()}
      if has(m("funding")) {[基金项目：#m("funding")]}
    })
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)}
  let intro=heads.at(0,default:none)
  let next-head=heads.at(1,default:none)
  let opening=intro!=none and intro.body in ([引言],[前言],[绪论]) and (next-head==none or next-head.fields().at("level",default:next-head.fields().at("depth",default:1))==1)
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if opening {if a.first()==1 {return []};a.at(0)-=1}
    a.map(str).join(".")
  },supplement:[节])
  show heading.where(level:1):h=>if opening and h.body in ([引言],[前言],[绪论]) {[]}else{h}
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:latin-serif.slice(0,3)+zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) {
      let n=numbering(f.numbering,..f.counter.at(f.location()))
      link(f.location(),[#if f.kind==image {[图]}else{[表]} #n])
    }else{r}
  }
  set table(align:left+top)
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(body) {body}
  if has(s("appendix")) {{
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
  if signed and has(s("acknowledgements")) {line([#strong[致谢：]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    line([参考文献],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:15pt,weight:"bold",where:center,sticky:true,above:10pt)}
  if names.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(people(en:true),font:latin-serif,where:center,sticky:true)}
  if units.len()>0 and (names.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or names.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line([(#institutes(en:true))],font:latin-serif,size:10.5pt,where:center)}
  if has(s("abstract-en")) {line([#strong[Abstract]　#s("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0 {line([#strong[Key words]　#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if signed and has(m("funding_en")) {line([Supported by #m("funding_en")],font:latin-serif,size:9pt)}
}
