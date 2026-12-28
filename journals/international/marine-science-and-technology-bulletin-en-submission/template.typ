#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let title-only=g("output")=="title-page"
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25mm,footer:context align(center,text(font:latin-serif,size:11pt,counter(page).display("1"))))
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:28.35pt,all:true),leading:15.6pt,spacing:15.6pt)
  let r(v,n:12pt,above:0pt,below:0pt,hold:false)=block(width:100%,above:above,below:below,sticky:hold,{
    set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    align(left,text(size:n,v))
  })
  set heading(numbering:none)
  show heading:h=>r(strong(h.body),above:if h.level==1{12pt}else{0pt},below:if h.level==1{12pt}else{0pt},hold:true)
  let disclosures=(
    ("contributions",[Authors’ Contributions]),("conflict",[Conflict of Interest]),
    ("welfare",[Statement on the Welfare of Animals]),("human_rights",[Statement of Human Rights]),
    ("funding",[Funding]),("data_availability",[Data Availability Statement]),("ai_use",[AI Disclosure]),
  )
  let declarations(anonymous:false)={
    let decl=disclosures.filter(((k,_))=>ok(g(if anonymous{"blind_"+k}else{k})))
    if decl.len()>0{
      heading(level:1)[Compliance with Ethical Standards]
      for (k,label) in decl{
        heading(level:2,label)
        g(if anonymous{"blind_"+k}else{k})
      }
    }
  }
  let thanks()={
    if ok(s("acknowledgements")){
      heading(level:1)[Acknowledgements]
      s("acknowledgements")
    }
  }
  if aa.len()>0 or title-only{
    r(strong(meta.title),below:12pt,hold:true)
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let assigned=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let all=assigned.flatten().dedup()
    let corresponding(a)=a.name==g("corresponding") or a.at("corresponding",default:false)
    let value(k,i)=g(k).split("|").at(i,default:"").replace(regex("^\\s+|\\s+$"),"")
    if aa.len()>0{
      r(aa.enumerate().map(((i,a))=>{
        let badge=assigned.at(i).map(u=>str(all.position(v=>v==u)+1)).join(",")+(if corresponding(a){"*"}else{""})
        [#a.name#if ok(badge){super(badge)}]
      }).join(", "),below:8pt)
    }
    for (i,u) in all.enumerate(){
      r([#super(str(i+1)) #u],hold:true)
      for (j,a) in aa.enumerate().filter(((j,_))=>u in assigned.at(j)){
        if assigned.at(j).first()==u{
          let email=a.at("email",default:value("author_emails",j))
          let orcid=a.at("orcid",default:value("orcids",j))
          if ok(email) or ok(orcid){
            let uri=if orcid.starts-with("https://orcid.org/"){orcid}else{"https://orcid.org/"+orcid}
            r([#a.name #if ok(email){[ · #link("mailto:"+email,email)]}#if ok(orcid){[ · ORCID: #link(uri,uri)]}])
          }
        }
      }
    }
    if ok(g("email")){r([*Correspondence:* #link("mailto:"+g("email"),g("email"))])}
    if ok(g("phone")){r([*Tel:* #g("phone")])}
    if ok(g("fax")){r([*Fax:* #g("fax")])}
    if not title-only{pagebreak(weak:true)}
  }
  if not title-only{
    set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:9pt) if meta.at("line_numbers",default:true)
    r(strong(meta.title),below:12pt,hold:true)
    if ok(s("abstract")){heading(level:1)[Abstract];r(s("abstract"))}
    if meta.keywords_list.len()>0{
      r([*Keywords:* #meta.keywords_list.sorted(key:lower).join(", ")],below:12pt)
    }
    set math.equation(numbering:"(1)")
    set figure(numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set block(above:12pt,below:12pt)
    show figure.caption:c=>context r([#c.supplement #c.counter.display(c.numbering). #c.body],below:6pt,hold:c.kind==table)
    show table:set table(stroke:none,inset:4pt)
    show table.cell:set align(left+top)
    show table.cell:set text(size:12pt)
    show table.cell:set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    show table.cell:set par.line(numbering:none)
    show table.cell.where(y:0):set align(center+top)
    show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
    if ok(s("body")){s("body")}
    if not blind{thanks()}
    declarations(anonymous:blind)
    if ok(s("bibliography")){
      heading(level:1)[References]
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,hanging-indent:.5in,entry-spacing:15.6pt)
    }
    if ok(s("appendix")){s("appendix")}
  }
}
