#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let v=meta.at(k,default:default)
    if v==none{default}else{v}
  }
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.6pt,spacing:4.6pt,first-line-indent:(amount:22pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:4.6pt,sticky:true)
  set figure(gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  {
    set par(first-line-indent:0pt,spacing:7pt)
    if has(m("title")) or authors.len()>0{
      block(m("article_type",default:"Original Article"))
    }
    if has(m("title")){block(width:100%,text(size:12pt,weight:"bold",m("title")))}
    if authors.len()>0{
      let address-owner=m("present_address_author")
      let address-linked=has(m("present_address")) and has(address-owner) and authors.filter(a=>a.at("name",default:"")==address-owner).len()==1
      let byline=authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}#if address-linked and a.at("name",default:"")==address-owner{footnote(m("present_address"))}]
      }).join([, ])
      block(width:100%)[#byline]
      if not address-linked and has(m("present_address")){block(width:100%)[Present address: #if has(address-owner){[#address-owner — ]}#m("present_address")]}
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    if not blind and authors.len()==0 and has(m("present_address")){block(width:100%)[Present address: #m("present_address")]}
    if not blind and (contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax"))){
      block(sticky:true,strong([Corresponding author]))
      for a in contacts{
        block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(m("correspondence_address")){block(m("correspondence_address"))}
      if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
      if has(m("correspondence_fax")){block([Facsimile: #m("correspondence_fax")])}
    }
    if has(m("word_count")){block([#strong([Word count:]) #m("word_count")])}
    if has(s("body")) or has(s("tables")) or has(s("figures")){
      context{
        let nt=query(figure.where(kind:table)).len()
        let nf=query(figure.where(kind:image)).len()
        block([#strong([Numbers of tables and figures:]) #nt tables and #nf figures])
      }
    }
    if not blind and has(s("author-contributions")){
      block(sticky:true,strong([Author contributions]))
      s("author-contributions")
    }
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0 or has(s("abbreviations")) or has(m("trial_registration")){
    pagebreak(weak:true)
    if has(s("abstract")){
      heading(numbering:none,[Summary])
      text(weight:"bold",s("abstract"))
    }
    if has(m("trial_registration")){block([#strong([Clinical trial registration:]) #m("trial_registration")])}
    if m("keywords_list",default:()).len()>0{block(strong([Key words: #m("keywords_list",default:()).join(", ")]))}
    if has(s("abbreviations")){heading(numbering:none,[Abbreviations]);s("abbreviations")}
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  if not blind and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgments])
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
  }
  if not blind and has(s("conflict-of-interest")){
    heading(numbering:none,[Conflict of Interest])
    s("conflict-of-interest")
  }
  for (k,label) in (("ethics-approval","Ethics approval and consent to participate"),("patient-consent","Consent for publication"),("data-availability","Data availability"),("code-availability","Code availability")){
    if has(s(k)) and (not blind or k=="data-availability" or k=="code-availability"){heading(numbering:none,label);s(k)}
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:11pt,leading:4.6pt,entry-spacing:4.6pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendices])
    counter(heading).update(0)
    set heading(numbering:"I.1")
    s("appendix")
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    if fs.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      if has(s("figure-legends")){s("figure-legends")}else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  for k in ("tables","figures","supplementary"){
    if has(s(k)){
      pagebreak(weak:true)
      if k=="supplementary"{heading(numbering:none,[Supplementary material])}
      s(k)
    }
  }
}
