#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-usage": slots.at("ai-usage-blind", default: none))} else {slots}
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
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
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14pt,spacing:14pt,first-line-indent:(amount:48pt,all:true),justify:false)
  set par.line(numbering:"1",numbering-scope:"page",number-clearance:8pt)
  set heading(numbering:none)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:14pt,below:14pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  show figure.caption:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:n=>numbering("a)",n))
  show footnote.entry:set par.line(numbering:none)
  {
    set par(first-line-indent:0pt)
    set par.line(numbering:"1",numbering-scope:"page")
    if has(m("title")) or authors.len()>0{block(m("article_type",default:"Full Paper"))}
    if has(m("title")){align(center,block(width:100%,m("title")))}
    if authors.len()>0{
      align(center,block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
      }).join([, ],last:[ and ])))
      for (i,u) in orgs.enumerate(){align(center,block(width:100%,[#super(str(i+1)) #u]))}
    }
    if has(m("running_title")){block([Running title: #m("running_title")])}
    if not blind and (contacts.len()>0 or has(m("correspondence_address"))){
      block(sticky:true,[Correspondence:])
      for a in contacts{
        block([#a.at("name",default:"")#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(m("correspondence_address")){block(m("correspondence_address"))}
    }
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    pagebreak(weak:true)
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
    if m("keywords_list",default:()).len()>0{
      block([#strong([Key words:]) #m("keywords_list",default:()).sorted(key:k=>lower(k)).join(", ")])
    }
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  for (k,label) in (
    ("ethics-approval","Ethical approval"),
    ("funding","Funding"),
    ("acknowledgements","Acknowledgments"),
    ("author-contributions","Author Contributions"),
    ("conflict-of-interest","Conflicts of Interest"),
    ("ai-usage","Declaration of AI and AI-assisted Technologies"),
  ){
    if has(s(k)) and (not blind or k=="ai-usage"){
      heading(numbering:none,label)
      s(k)
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.numbering!="S1")
    if fs.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Legends to Figures])
      if has(s("figure-legends")){s("figure-legends")}else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  for k in ("tables","figures"){
    if has(s(k)){pagebreak(weak:true);set par.line(numbering:none);s(k)}
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Materials])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    s("supplementary")
  }
  if has(s("japanese-summary")) or has(m("japanese_title")) or has(s("japanese-keywords")){
    pagebreak(weak:true)
    set par.line(numbering:"1",numbering-scope:"page",number-clearance:8pt)
    oni-passage("ja",{
      set par(first-line-indent:0pt,leading:14pt,spacing:14pt)
      if has(m("japanese_title")){align(center,block(width:100%,m("japanese_title")))}
      if not blind and has(m("japanese_authors")){align(center,block(width:100%,m("japanese_authors")))}
      if not blind and has(m("japanese_affiliations")){block(m("japanese_affiliations"))}
      if has(s("japanese-summary")){s("japanese-summary")}
      if has(s("japanese-keywords")){block([キーワード：#s("japanese-keywords")])}
    })
  }
}
