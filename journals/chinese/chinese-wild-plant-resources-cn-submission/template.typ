#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let para(body,where:left,font:zh-serif,size:10.5pt,bold:false,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:where==left)
    align(where,body)
  })
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.at("name",default:"")) or has(u.at("name_en",default:"")))
  let orgs=authors.map(units).flatten().dedup()
  let show-author(a,en:false)={
    let name=if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
    let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1)).dedup()
    [#name#if orgs.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let byline(en:false)={
    if authors.len()>0{para(authors.map(a=>show-author(a,en:en)).join(if en{", "}else{"，"}),where:center,font:if en{latin-serif}else{zh-serif},sticky:true)}
    if orgs.len()>0{
      let orgline=orgs.enumerate().map(((i,u))=>{
        let v=if en and has(u.at("name_en",default:"")){u.name_en}else if has(u.at("name",default:"")){u.name}else{u.name_en}
        [#if orgs.len()>1{super(str(i+1))} #v]
      }).join(if en{"; "}else{"；"})
      para(orgline,where:center,font:if en{latin-serif}else{zh-serif})
    }
  }
  if has(meta.title){para(meta.title,where:center,font:zh-strong,size:18pt,bold:true,sticky:true)}
  if named{byline()}
  if has(s("abstract")){para([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{para([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("title_en")){para(g("title_en"),where:center,font:latin-serif,size:16pt,bold:true,above:9pt,sticky:true)}
  if named and (authors.any(a=>has(a.at("name_en",default:""))) or orgs.any(u=>has(u.at("name_en",default:"")))){byline(en:true)}
  if has(s("abstract-en")){para([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{para([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if named{
    if has(g("funding")) or has(s("funding")){para([基金项目：#g("funding")#if has(s("funding")) and number-text(s("funding"))!=g("funding"){if has(g("funding")){[；]};s("funding")}])}
    if has(g("author_bio")){para([第一作者简介：#g("author_bio")])}
    if has(s("author-note")){para(s("author-note"))}
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set heading(supplement:[附录],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([附录 #letter#if h.body!=[附录]{[　#h.body]}]))
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[（#numbering("A1",i+1,n)）])
        if cuts.len()==0{heading(level:1)[附录]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  if named and has(s("acknowledgements")){heading(numbering:none,outlined:false)[致谢];s("acknowledgements")}
  if has(s("supplement")){heading(numbering:none,outlined:false)[补充材料];s("supplement")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[参考文献]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:2em)}
    else{s("bib_manual")}
  }
}
