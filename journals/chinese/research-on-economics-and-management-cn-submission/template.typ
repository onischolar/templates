#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutions=affiliations.map(u=>u.name).filter(present).dedup()
  let translation(unit)={
    let r=affiliations.find(u=>u.name==unit and present(u.at("name_en",default:none)))
    if r!=none {r.name_en}
  }
  let contributors(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>present(a.at(k,default:none)))
    if aa.len()>0 {
      align(center,block(sticky:true,below:6pt,aa.map(a=>{
        let nn=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in institutions and (not en or translation(u)!=none))
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(k)#if institutions.len()>1 and nn.len()>0 {super(nn.join(","))}]
      }).join(if en {", "}else{"，"})))
      let lines=institutions.enumerate().map(((i,u))=>{
        let name=if en {translation(u)}else{u}
        if name!=none {[#if institutions.len()>1 {[#(i+1). ]}#name]}
      }).filter(x=>x!=none)
      if lines.len()>0 {
        align(center,block(below:7pt,if en {[(#lines.join("; "))]}else{[（#lines.join("；")）]}))
      }
    }
  }
  let flow(sz:10.5pt,pitch:15.6pt,face:zh-serif,locale:"zh",indent:21pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let field(k,v,follow:false)=if present(v) {block(sticky:follow,above:4pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:9pt,below:6pt,text(font:zh-sans,size:9pt,weight:"bold",it))
  set page(paper:"a4",margin:(top:34mm,bottom:25mm,left:24mm,right:16mm),header:none,footer:context {
    if here().page()==1 and present(value("received_date")) {
      text(font:zh-kai,size:7.5pt,[收稿日期：#value("received_date")])
    }
  })
  set document(title:meta.title,author:authors.map(x=>x.name))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1．",n.last())}
    else {numbering("（1）",n.last())}
  })
  show heading:it=>context {
    let level=it.level
    let item=text(font:if level==2 {zh-sans}else{zh-serif},size:if level==1 {12pt}else{10.5pt},
      weight:if level<=2 {"bold"}else{"regular"},
      [#if it.numbering!=none {counter(heading).display(it.numbering);h(.33em)}#it.body])
    if level==4 {[#item#h(.5em)]}
    else {block(sticky:true,above:if level==1 {8pt}else{4pt},below:4pt,inset:(left:21pt),{
      if level==1 {set text(top-edge:12pt,bottom-edge:0pt);set par(leading:6pt,spacing:6pt);item}else{item}
    })}
  }
  set table(stroke:.5pt,inset:(x:5pt,y:3.2pt))
  show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set block(above:15.6pt,below:15.6pt)
  show figure.where(kind:image):set block(above:15.6pt,below:15.6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  show footnote.entry:set text(size:7.5pt,font:zh-serif,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:flow()
  align(center,block(sticky:true,below:8pt,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    text(font:zh-serif,size:24pt,weight:"bold",top-edge:24pt,bottom-edge:0pt,meta.title)
  }))
  if present(value("subtitle")) {
    align(center,block(sticky:true,below:8pt,text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt,[——#value("subtitle")])))
  }
  if named {contributors()}
  {
    show:flow(face:zh-fangsong)
    field("内容提要：",slots.at("abstract",default:none),follow:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join(" "))}
  }
  {
    let codes=(("中图分类号：","clc"),("文献标识码：","doc_code"),("文章编号：","article_number"))
      .filter(((_,k))=>present(value(k))).map(((s,k))=>[#s#value(k)])
    if codes.len()>0 {block(above:4pt,codes.join(h(1em)))}
  }
  v(15.6pt)
  oni-run-in-headings(slots.body,levels:(4,))
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    section([参考文献：])
    show:flow(sz:7.5pt,pitch:12pt,indent:15pt,just:false)
    render-bib(slots.at("bib_manual", default: none))
    for e in slots.bib_entries.filter(e=>e.lang!="zh")+slots.bib_entries.filter(e=>e.lang=="zh") {
      block(width:100%,breakable:true,below:4.5pt,{
        if e.target!=none {[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(face:latin-serif,locale:"en",indent:2em,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:10pt,below:7pt,
      text(size:12pt,weight:"bold",value("title_en"))))}
    if named {contributors(en:true)}
    let abstract=slots.at("abstract-en",default:none)
    if present(abstract) {block(sticky:meta.keywords_en_list.len()>0,above:4pt,{
      set par(first-line-indent:0pt)
      [#h(2em)#strong[Abstract: ]#abstract]
    })}
    if meta.keywords_en_list.len()>0 {field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if "appendix" in slots {{
      let ap-content=slots.appendix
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
