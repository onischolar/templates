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
  let part=m("document_part",default:"Complete manuscript")
  let article=m("article_type",default:"Original Research")
  let erratum=article=="Erratum"
  let blind=meta.is_blind
  let authors=if blind{()}else{m("authors",default:())}
  let degrees=m("author_degrees").split(";")
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:m("paper_size",default:"a4"),margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:18pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:n=>{
    let signs=("*","†","‡","§","∥","¶","#")
    signs.at(calc.rem(n - 1,signs.len()))*calc.ceil(n / signs.len())
  })
  if part in ("Complete manuscript","Title page","Blinded main manuscript"){
    {
      set par(first-line-indent:0pt)
      if has(m("title")){block([#strong([Title:]) #m("title")])}
      if has(m("running_title")){block([#strong([Running Title (Short Title):]) #m("running_title")])}
      if authors.len()>0{
        block(above:27.6pt,below:27.6pt,[
          #strong([Authors:])
          #authors.enumerate().map(((i,a))=>{
            let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
            let degree=a.at("degree",default:degrees.at(i,default:""))
            [#a.at("name",default:"")#if has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
          }).join([, ],last:[, and ])
        ])
      }
      if orgs.len()>0{
        block(sticky:true,strong([Affiliation:]))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      }
      if not blind{
        if has(s("equal-contribution")){s("equal-contribution")}
        let os=authors.filter(a=>has(a.at("orcid",default:"")))
        for a in os{block([ORCID: #a.at("name",default:"") #a.orcid])}
      }
      if has(m("total_word_count")){
        block([#strong([Total words:]) #m("total_word_count")#if has(m("abstract_word_count")){[ (Abstract: #m("abstract_word_count"))]}])
      }else if has(m("abstract_word_count")){
        block([#strong([Abstract word count:]) #m("abstract_word_count")])
      }
      if has(m("figure_table_count")){block([#strong([Number of Figures and Table:]) #m("figure_table_count")])}
      if not blind{
        if contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax")){
          block(sticky:true,strong([Correspondence:]))
          for a in contacts{block([#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])}
          if has(m("correspondence_address")){block(m("correspondence_address"))}
          if has(m("correspondence_phone")){block([Phone: #m("correspondence_phone")])}
          if has(m("correspondence_fax")){block([FAX: #m("correspondence_fax")])}
          for a in contacts{if has(a.at("email",default:"")){block([Email: #a.email])}}
        }
        if not erratum{
          for (k,label) in (("funding","Funding information"),("conflict-of-interest","Disclosure"),("author-contributions","Author Contribution")){
            if has(s(k)){block(sticky:true,strong(label+":"));s(k)}
          }
          if part=="Title page" and has(s("acknowledgements")){block(sticky:true,strong([Acknowledgements:]));s("acknowledgements")}
        }
      }
    }
  }
  if part!="Title page"{
    if erratum{
      if has(m("erratum_subject")){block([#strong([Erratum:]) Correction of #m("erratum_subject")])}
      if has(s("body")){block(sticky:true,strong([To the Editor:]));s("body")}
      for (k,label) in (("erratum-before","Before Correction"),("erratum-after","After Correction")){
        if has(s(k)){heading(numbering:none,label);s(k)}
      }
    }else{
      if has(s("author-summary")){
        if has(m("title")) or authors.len()>0{pagebreak(weak:true)}
        heading(numbering:none,[Author's summary])
        s("author-summary")
      }
      let aks=("abstract-background-objectives","abstract-methods","abstract-results","abstract-conclusions")
      let als=("Background and Objectives","Methods","Results","Conclusions")
      let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
      let kw=m("keywords_list",default:())
      if abs or kw.len()>0{
        if not has(s("author-summary")) and (has(m("title")) or authors.len()>0){pagebreak(weak:true)}
        if abs{
          heading(numbering:none,[Abstract])
          if has(s("abstract")){s("abstract")}
          for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
        }
        if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
      }
      if has(s("body")){
        if abs or kw.len()>0 or has(s("author-summary")) or (article in ("Original Research","State of the Art Review","Clinical Practice Guideline","Special Issue","Perspective for Outbreaking Issues") and (has(m("title")) or authors.len()>0)){pagebreak(weak:true)}
        s("body")
      }
      if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgements]);s("acknowledgements")}
      if not blind{
        for (k,label) in (("funding","Funding"),("conflict-of-interest","Disclosures")){
          if has(s(k)){heading(numbering:none,label);s(k)}
        }
      }
    }
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
    if has(s("appendix")){
      heading(numbering:none,[Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.supplement!=[Supplementary Figure])
      if fs.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        block(sticky:true,strong([Figure Legends]))
        if has(s("figure-legends")){s("figure-legends")}else{
          for f in fs{
            let c=f.caption
            let n=numbering(f.numbering,..c.counter.at(f.location()))
            block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
          }
        }
      }
    }
    if has(s("figures")){pagebreak(weak:true);s("figures")}
    if has(s("tables")){pagebreak(weak:true);s("tables")}
    if has(s("supplementary")){
      pagebreak(weak:true)
      heading(numbering:none,[Supplemental Materials])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
      s("supplementary")
    }
    for (k,label) in (("graphical-abstract","Graphical abstract"),("representative-image","Representative image")){
      if has(s(k)){
        pagebreak(weak:true)
        heading(numbering:none,label)
        show figure.where(kind:image):set figure(numbering:none)
        s(k)
      }
    }
  }
  if not erratum and part!="Title page" and (has(s("erratum-before")) or has(s("erratum-after"))) {block(width:100%,oni-export-notice("Correction fields are for an Erratum. Select “Erratum” as the article type to export them.","更正前后栏目用于勘误稿，请将稿件类型选择为“勘误”导出。","更正前後欄目用於勘誤稿，請將稿件類型選擇為「勘誤」匯出。"))}
}
