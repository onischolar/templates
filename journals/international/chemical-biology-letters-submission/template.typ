#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let article=mode=="article"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  if correspondents.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{correspondents=(first,)}}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set page(width:595.45pt,height:792pt,margin:(x:43.2pt,y:36pt),numbering:"1",number-align:bottom+right,header:context{if counter(page).get().first()>1 and authors.len()>0{align(right,text(size:8pt,style:"italic",authors.first().name+if authors.len()>1{" et al."}else{""}))}}) if article
  set text(font:("Times New Roman",)+latin-serif,size:if article{9.5pt}else{12pt},lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:if article{10.1pt}else{0pt},leading:if article{2.5pt}else{1.8pt},spacing:if article{2.5pt}else{6pt},justify:article)
  set heading(numbering:none)
  show heading:set text(size:if article{11pt}else{12pt},weight:"bold",font:if article{("Cambria",)+latin-serif}else{latin-serif},fill:if article{rgb("#973735")}else{black})
  show heading:set block(above:if article{6pt}else{10pt},below:if article{3pt}else{6pt},sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>if article{smallcaps(h)}else{h}
  show heading.where(level:2):set text(size:if article{10pt}else{12pt},style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if article{9pt}else{12pt})
  show figure.caption:set par(first-line-indent:0pt,leading:if article{1.8pt}else{1.8pt},spacing:3pt)
  show figure.caption:set align(left)
  set table(stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)},inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set text(size:if article{9pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:if article{1.35pt}else{1.8pt},spacing:3pt)
  let safe(k)=s(if named{k}else{k+"-blind"})
  let section(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  let statement(k,title)=if has(safe(k)){heading(numbering:none,title);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,above:if article{18pt}else{0pt},below:12pt,sticky:true,text(size:if article{14pt}else{16pt},font:if article{("Helvetica",)+latin-sans}else{latin-serif},fill:if article{rgb("#9E0000")}else{black},weight:"bold",meta.title))}
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:if article{7pt}else{8pt},text(font:if article{("Helvetica",)+latin-sans}else{latin-serif},size:if article{11pt}else{12pt},authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", ")))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:if article{6pt}else{4pt},text(size:if article{9pt}else{12pt},style:if article{"italic"}else{"normal"},[#super(str(i+1)) #u]))}
      for a in authors{
        if (("email","orcid","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}#if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References and notes]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if article{8pt}else{12pt},leading:if article{2pt}else{1.8pt},entry-spacing:if article{2pt}else{3pt},hanging-indent:if article{7.2pt}else{.5in})}else{s("bib_manual")}
  }
  let front()={
    if has(g("article_type")){block(above:0pt,below:6pt,emph(g("article_type")))}
    title()
    if named{title-details()}
    if article and has(s("graphical-abstract")){
      {set figure(numbering:none);align(center,s("graphical-abstract"))}
      counter(figure.where(kind:image)).update(0)
    }
    {
      set text(size:if article{9pt}else{12pt})
      set par(first-line-indent:0pt,leading:if article{2pt}else{1.8pt},spacing:6pt,justify:article)
      section("abstract",[Abstract])
      if meta.keywords_list.len()>0{block([*Keywords:* #emph(meta.keywords_list.join(", "))])}
    }
  }
  let body-flow()={
    let body=s("body")
    let src=if has(body){body.at("children",default:(body,))}else{()}
    let groups=()
    let grp=(head:none,items:())
    for v in src{
      if v.func()==heading and v.depth==1{
        if grp.head!=none or grp.items.len()>0{groups.push(grp)}
        grp=(head:v,items:())
      }else{grp.items.push(v)}
    }
    if grp.head!=none or grp.items.len()>0{groups.push(grp)}
    let kind(h)=if h==none{"unknown"}else{
      let x=lower(number-text(h.body))
      if x in ("results","discussion","results and discussion"){ "results" }
      else if x in ("methods","materials and methods","experimental procedures","experimental protocol","experimental section"){ "methods" }
      else if x in ("conclusion","conclusions"){ "conclusions" }
      else if x=="introduction"{"introduction"}else{"unknown"}
    }
    let order=("introduction","results","methods","conclusions")
    let known=groups.filter(x=>kind(x.head)!="unknown")
    let unknown=groups.filter(x=>kind(x.head)=="unknown")
    for x in unknown.filter(x=>x.head==none){x.items.join()}
    let emit(k,label,slots-keys)={
      let gs=known.filter(x=>kind(x.head)==k)
      let fields=slots-keys.map(s).filter(has)
      let extras=if k=="methods"{(safe("methods-ai"),safe("ethics")).filter(has)}else{()}
      if gs.len()>0 or fields.len()>0 or extras.len()>0{
        heading(label)
        fields.join(parbreak());if fields.len()>0{parbreak()}
        if k=="methods"{if has(safe("ethics")){block([*Ethical declaration:* #safe("ethics")])};if has(safe("methods-ai")){block([*AI use in methods:* #safe("methods-ai")])}}
        for x in gs{x.items.join();parbreak()}
      }
    }
    emit("introduction",[Introduction],("introduction",))
    emit("results",[Results and discussion],("results","discussion"))
    emit("methods",[Experimental procedures],("methods",))
    emit("conclusions",[Conclusion],("conclusions",))
    for x in unknown.filter(x=>x.head!=none){x.head;x.items.join();parbreak()}
    s("tables");s("figures")
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    section("appendix",[Appendix])
  }
  let statements()={
    if named{section("acknowledgements",[Acknowledgments]);section("author-contributions",[Author contributions CRediT statement])}
    statement("funding",[Funding])
    statement("data-availability",[Data availability])
    statement("ai-declaration",[AI use declaration])
    if has(safe("competing-interests")){heading[Conflict of Interest Statement];safe("competing-interests");parbreak()}else if g("no_competing_interests",d:false){heading[Conflict of Interest Statement];[None declared.];parbreak()}
    if has(s("supplementary-information")) or has(s("supporting-information")) or has(s("supplementary")) or has(s("supporting-description")){
      heading[Supplementary Information]
      s("supplementary-information")
      if has(s("supporting-information")) or has(s("supplementary")) or has(s("supporting-description")){block([Supplementary material is supplied separately.])}
    }
  }
  let supplement()={section("supporting-description",[Summary of supplementary material]);section("supporting-information",[Supporting information]);section("supplementary",[Supplementary material])}
  let biographies()=if named{section("author-biography",[Author biographies]);{set figure(numbering:none);s("author-photos")}}
  if mode=="graphical-abstract"{set figure(numbering:none);s("graphical-abstract");return}
  if mode=="supplement"{title();supplement();return}
  if mode=="cover-letter"{if named{title();title-details();section("cover-letter",[Cover letter]);section("suggested-reviewers",[Suggested reviewers])};return}
  front()
  let main()={body-flow();appendices();statements();refs();biographies()}
  if article{columns(2,gutter:18pt,main())}else{main()}
  if mode=="preview"{
    if has(s("graphical-abstract")){section("graphical-abstract",[Graphical abstract])}
    supplement()
    if named{section("cover-letter",[Cover letter]);section("suggested-reviewers",[Suggested reviewers])}
  }else{
    if not article and has(s("graphical-abstract")){block([Graphical abstract is submitted separately.])}
    if named and (has(s("cover-letter")) or has(s("suggested-reviewers"))){block([The cover letter and reviewer suggestions are supplied separately.])}
  }
}
