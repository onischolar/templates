#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en,zh,tw)={
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=m("document_part",default:"Manuscript")
  let article=m("article_type",default:"Original Article")
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14.3pt,spacing:14.3pt,first-line-indent:(amount:18pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:14.3pt,below:14.3pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:14.3pt)
  show figure.where(kind:table):it=>{
    show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    set par(leading:1.65pt,spacing:1.65pt)
    it
  }
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a")
  if part=="Manuscript"{
    {
      set par(first-line-indent:0pt)
      if has(m("title")){block(width:100%,strong(m("title")))}
      if authors.len()>0{
        block(width:100%,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]
        }).join([, ],last:[, and ]))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      }
      if has(m("running_title")){block([Running title: #m("running_title")])}
      if not blind and has(s("equal-contribution")){s("equal-contribution")}
      if not blind and (contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax"))){
        block(sticky:true,strong([Correspondence:]))
        for a in contacts{block([#a.at("name",default:"")])}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Tel: #m("correspondence_phone")])}
        if has(m("correspondence_fax")){block([Fax: #m("correspondence_fax")])}
        for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
      }
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      for a in os{block([ORCID: #a.at("name",default:"") #a.orcid])}
      if has(m("title")) or authors.len()>0{block(article)}
    }
    if has(s("abstract")) or m("keywords_list",default:()).len()>0{
      if has(m("title")) or authors.len()>0{pagebreak(weak:true)}
      if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
      let kw=m("keywords_list",default:()).sorted(key:x=>lower(str(x)))
      if kw.len()>0{block([#strong([Key Words:]) #kw.join(", ")])}
    }
    if has(s("body")){
      if has(m("title")) or authors.len()>0 or has(s("abstract")){pagebreak(weak:true)}
      s("body")
    }
    if not blind{
      for (k,label) in (("funding","Funding"),("acknowledgements","Acknowledgements"),("conflict-of-interest","Conflicts of Interest")){
        if has(s(k)){heading(numbering:none,label);s(k)}
      }
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.supplement!=[Supplementary Fig.])
      if fs.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        block(sticky:true,strong([Figure legends]))
        if has(s("figure-legends")){s("figure-legends")}else{
          for f in fs{
            let c=f.caption
            let n=numbering(f.numbering,..c.counter.at(f.location()))
            block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
          }
        }
      }
    }
    if has(s("tables")){
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      pagebreak(weak:true)
      s("tables")
    }
    if has(s("figures")){pagebreak(weak:true);s("figures")}
    if has(s("supplementary")){
      pagebreak(weak:true)
      heading(numbering:none,[Supplementary data])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
      s("supplementary")
    }
    if not blind and has(s("author-contributions")){
      pagebreak(weak:true)
      heading(numbering:none,[Author contributions statement])
      s("author-contributions")
    }
  }else if part=="Highlights"{
    if has(s("highlights")){
      if has(m("title")){block(width:100%,strong([Highlights – #m("title")]))}
      else{heading(numbering:none,[Highlights])}
      s("highlights")
    }
  }else if part=="Graphical abstract" and has(s("graphical-abstract")){
    set page(numbering:none)
    set text(font:("Arial",)+latin-sans,size:11pt)
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
  if part=="Manuscript" and has(s("highlights")) {block(width:100%,oni-export-notice("Highlights: Select “Highlights” to export the separate file.","研究亮点：请选择“研究亮点”导出独立文件。","研究亮點：請選擇「研究亮點」匯出獨立檔案。"))}
  if part=="Manuscript" and has(s("graphical-abstract")) {block(width:100%,oni-export-notice("Graphical abstract: Select “Graphical abstract” to export the separate file.","图文摘要：请选择“图文摘要”导出独立文件。","圖文摘要：請選擇「圖文摘要」匯出獨立檔案。"))}
}
