#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=m("document_part",default:"Complete manuscript")
  let article=m("article_type",default:"Original Article")
  let blind=m("is_blind",default:false) or part=="Blinded main manuscript" or part=="Abstract"
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:18pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a")
  if part in ("Complete manuscript","Title page","Blinded main manuscript"){
    {
      set par(first-line-indent:0pt)
      if has(m("title")){block(width:100%,align(center,strong(m("title"))))}
      if authors.len()>0{
        block(width:100%,align(center,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ],last:[, and ])))
        for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      }
      if not blind{
        if has(m("running_title")){block([Running title: #m("running_title")])}
        if has(s("equal-contribution")){s("equal-contribution")}
        if contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax")){
          block(sticky:true,strong([Correspondence:]))
          for a in contacts{block(a.at("name",default:""))}
          if has(m("correspondence_address")){block(m("correspondence_address"))}
          if has(m("correspondence_phone")){block([Tel: #m("correspondence_phone")])}
          if has(m("correspondence_fax")){block([Fax: #m("correspondence_fax")])}
          for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
        }
        let os=authors.filter(a=>has(a.at("orcid",default:"")))
        for a in os{block([ORCID: #a.at("name",default:"") #a.orcid])}
        if has(m("abstract_word_count")){block([Abstract word count: #m("abstract_word_count")])}
        if has(m("main_word_count")){block([Text word count: #m("main_word_count")])}
        for (k,label) in (("funding","Funding"),("author-contributions","Author Contribution"),("ethics-approval","Ethics Statement")){
          if has(s(k)){block(sticky:true,strong(label+":"));s(k)}
        }
        if part=="Title page" and has(s("acknowledgements")){block(sticky:true,strong([Acknowledgments:]));s("acknowledgements")}
        if part=="Title page" and has(s("conflict-of-interest")){block(sticky:true,strong([Conflicts of interest:]));s("conflict-of-interest")}
      }
    }
  }
  if part in ("Complete manuscript","Blinded main manuscript","Abstract"){
    let aks=("abstract-purpose","abstract-materials-methods","abstract-results","abstract-conclusions")
    let als=("Purpose","Materials and Methods","Results","Conclusions")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:()).sorted(key:x=>lower(str(x)))
    if abs or kw.len()>0{
      if part!="Abstract" and (has(m("title")) or authors.len()>0){pagebreak(weak:true)}
      if part=="Abstract" and has(m("title")){block(width:100%,strong(m("title")))}
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }
    if part!="Abstract"{
      if has(s("body")){
        if abs or kw.len()>0 or (article in ("Original Article","Review Article","Special Article") and (has(m("title")) or authors.len()>0)){pagebreak(weak:true)}
        s("body")
      }
      if not blind{
        for (k,label) in (("conflict-of-interest","Conflicts of interest"),("acknowledgements","Acknowledgments")){
          if has(s(k)){heading(numbering:none,label);s(k)}
        }
      }
      if has(s("data-availability")){heading(numbering:none,[Data availability]);s("data-availability")}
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
      if has(s("figures")){pagebreak(weak:true);s("figures")}
      if has(s("tables")){
        show figure.where(kind:table):it=>{pagebreak(weak:true);it}
        pagebreak(weak:true)
        s("tables")
      }
      if has(s("graphical-abstract")){
        pagebreak(weak:true)
        heading(numbering:none,[Graphical abstract])
        show figure.where(kind:image):set figure(numbering:none)
        s("graphical-abstract")
      }
      if has(s("supplementary")){
        pagebreak(weak:true)
        heading(numbering:none,[Supplementary materials])
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"S1")
        show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
        s("supplementary")
      }
    }
  }
}
