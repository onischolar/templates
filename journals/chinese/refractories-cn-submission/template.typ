#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let match=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if match==none{none}else{match.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(y=>y==u)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{en-unit(u)}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:5.25pt,indent:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:(amount:indent,all:true),leading:5.25pt,spacing:5.25pt,justify:where==left)
    align(where,[#if indent!=0pt {h(indent)}#c])
  })
  let notes=()
  if named and has(p("funding")) {notes.push([基金项目：#p("funding")])}
  if named and has(p("author_bio")) {notes.push([第一作者简介：#p("author_bio")])}
  if named and has(p("correspondence")) {notes.push([通信地址及联系方式：#p("correspondence")])}
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,font:zh-strong,weight:"bold",where:center,below:10.5pt,sticky:true)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>author(a)).join("　"),font:zh-serif,size:12pt,where:center)}
  if units.len()>0 {row([#unit-list()],size:10.5pt,where:center,below:10.5pt)}
  if has(s("abstract")) {
    row([#text(font:zh-strong,weight:"bold")[摘　要：] #s("abstract")],font:zh-serif,indent:0pt)
  }
  if meta.keywords_list.len()>0 {
    row([#text(font:zh-strong,weight:"bold")[关键词：] #meta.keywords_list.join("；")],font:zh-serif,indent:0pt)
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  s("body")
  if named and has(s("acknowledgements")){
    row([#text(font:zh-strong,weight:"bold")[致谢] #s("acknowledgements")],size:9pt,font:zh-serif,indent:0pt)
  }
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
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,weight:"bold",where:center,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4.5pt)
  }
  let ens=authors.filter(a=>has(a.at("name_en",default:none)))
  if has(p("title_en")){
    row([#strong[#p("title_en")]#if ens.len()>0{[ #text(" / ")#ens.map(a=>author(a,en:true)).join(", ")]}],font:latin-serif,size:12pt,above:10.5pt,sticky:true)
  }
  if has(s("abstract-en")){
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,indent:0pt)
  }
  if meta.keywords_en_list.len()>0{
    row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,indent:0pt)
  }
  if authors.len()>0 {
    let first=authors.first()
    let first-units=first.affiliation_list.map(u=>u.at("name_en",default:none)).filter(has).dedup()
    if first-units.len()>0 {
      row([#emph[First author’s address:] #first-units.join("; ")],font:latin-serif,indent:0pt)
    }
    let other=units.filter(u=>has(en-unit(u)) and en-unit(u) not in first-units)
    if other.len()>0 {
      row([#emph[Other affiliations:] #other.map(u=>en-unit(u)).join("; ")],font:latin-serif,indent:0pt)
    }
  }

}
