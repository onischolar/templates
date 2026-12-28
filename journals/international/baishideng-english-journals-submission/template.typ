#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, zh, tw) = {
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
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let names=authors.map(a=>a.at("name",default:"")).filter(has)
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let art=m("article_type",default:"Basic Study")
  let research=("Basic Study","Case Control Study","Retrospective Cohort Study","Retrospective Study","Clinical Trials Study","Observational Study","Prospective Study","Randomized Controlled Trial","Randomized Clinical Trial","Evidence-Based Medicine","Systematic Review","Meta-Analysis","Scientometrics")
  let primary=if art in research{"ORIGINAL ARTICLE"}else{upper(art)}
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(x:1.25in,y:1in),footer:context{
    align(right,text(size:11pt,[#counter(page).display() / #counter(page).final().first()]))
  })
  set text(font:("Book Antiqua",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:10.4pt,spacing:10.4pt,first-line-indent:0.25in,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>{
    if it.numbering==none{block(sticky:true,above:22.4pt,below:10.4pt,upper(it.body))}else{it}
  }
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:10.4pt,below:10.4pt)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:10.4pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(label,value,after:22.4pt)=if has(value){
    block(width:100%,below:after,[
      #set par(first-line-indent:0pt)
      #strong(label) #value
    ])
  }
  if has(m("title")) or names.len()>0{
    field("Name of Journal:",emph(m("journal",default:"World Journal of Gastroenterology")),after:10.4pt)
    field("Manuscript NO:",m("manuscript_no"),after:10.4pt)
    field("Manuscript Type:",primary,after:22.4pt)
    if art in research{block(emph(art))}
    if has(m("title")){block(width:100%,below:22.4pt,strong(m("title")))}
    if has(m("running_title")){block(width:100%,below:22.4pt,m("running_title"))}
    if names.len()>0{block(width:100%,below:22.4pt,strong(names.join(", ")))}
    for u in orgs{
      let us=authors.enumerate().filter(((i,a))=>u in units.at(i)).map(((i,a))=>a.at("name",default:"")).filter(has)
      block(width:100%,below:22.4pt,[#strong(us.join(", ")), #u])
    }
    if not blind{
      field("Co-first authors:",m("co_first_authors"))
      field("Co-corresponding authors:",m("co_corresponding_authors"))
      field("Author contributions:",s("author-contributions"))
      field("Supported by",s("funding"))
      for a in contacts{
        let i=authors.position(x=>x==a)
        let addr=m("correspondence_address")
        let details=(a.at("name",default:""),m("correspondence_degree"),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
        field("Corresponding author:",[#details.join(", ")#if has(a.at("email",default:"")){[. #a.email]}])
      }
      if contacts.len()==0{field("Corresponding author:",m("correspondence_address"))}
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      for a in os{field("ORCID:",[#a.at("name",default:""): #a.orcid],after:10.4pt)}
    }
  }
  let aks=if art=="Case Report"{("abstract-background","abstract-case-summary","abstract-conclusion")}else{("abstract-background","abstract-aim","abstract-methods","abstract-results","abstract-conclusion")}
  let labels=if art=="Case Report"{("BACKGROUND","CASE SUMMARY","CONCLUSION")}else{("BACKGROUND","AIM","METHODS","RESULTS","CONCLUSION")}
  let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
  let kw=m("keywords_list",default:())
  if (has(m("title")) or names.len()>0) and (abs or kw.len()>0 or has(s("core-tip"))){pagebreak(weak:true)}
  if abs{
    block(sticky:true,strong([Abstract]))
    {
      set par(first-line-indent:0pt)
      if has(s("abstract")){s("abstract")}
      for (i,k) in aks.enumerate(){
        if has(s(k)){
          block(sticky:true,above:18pt,below:10.4pt,labels.at(i))
          s(k)
        }
      }
    }
  }
  if kw.len()>0{field("Key Words:",kw.join("; "))}
  field("Core Tip:",s("core-tip"))
  if has(s("body")){
    if abs or kw.len()>0{v(22.4pt)}
    s("body")
  }
  if not blind and has(s("acknowledgements")){
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:10.4pt,entry-spacing:10.4pt)
  }
  let statements=(("ethical-statement","Institutional review board statement:"),("animal-care","Institutional animal care and use committee statement:"),("informed-consent","Informed consent statement:"),("trial-registration","Clinical trial registration statement:"),("conflict-of-interest","Conflict-of-interest statement:"),("data-availability","Data sharing statement:"),("reporting-guidelines","Reporting guidelines statement:"),("ai-disclosure","AI disclosure:"))
  let shown=statements.filter(((k,label))=>has(s(k)) and (not blind or k=="data-availability"))
  if shown.len()>0{
    block(sticky:true,above:22.4pt,below:10.4pt,strong([Footnotes]))
    for (k,label) in shown{field(label,s(k))}
  }
  if has(s("article-highlights")){
    heading(numbering:none,[Article Highlights])
    s("article-highlights")
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  if has(s("figures")) or has(s("tables")){
    pagebreak(weak:true)
    block(sticky:true,strong([Figures and Tables]))
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:n=>[S#n])
    show figure.where(kind:table):set figure(numbering:n=>[S#n])
    s("supplementary")
  }
  if art!="Case Report" and has(s("abstract-case-summary")) {block(width:100%,oni-export-notice("Case summary is a Case Report abstract field. Select “Case Report” to export it.","病例摘要栏目用于病例报告，请选择“病例报告”导出。","病例摘要欄目用於病例報告，請選擇「病例報告」匯出。"))}
}
