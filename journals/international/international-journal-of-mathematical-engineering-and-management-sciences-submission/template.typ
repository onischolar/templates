#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:1.5in,bottom:1in,left:1in,right:1in),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:1.65pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:1.5pt,spacing:1.5pt,justify:false,first-line-indent:0pt)
  set table(align:center,stroke:(x:none,y:.45pt),inset:(x:3pt,y:3pt))
  show table:set text(size:8pt)
  show table.cell:set par(leading:1.2pt,spacing:1.2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1.35pt,spacing:1.35pt)
  let heading-text(t)=heading(numbering:none,t)
  let sect(t,k)=if has(s(k)){heading-text(t);s(k);parbreak()}
  let title-block()={
    if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))}
    if named{
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let corr=if selected.len()>0{selected.first()}else{authors.find(x=>has(x.at("email",default:"")))}
      for a in authors{
        block(width:100%,align(center,text(size:12pt,weight:"bold",a.name)))
        let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        if aff.len()>0{block(width:100%,align(center,text(size:10pt,aff.join("; "))))}
        for (lab,k) in (("Email","email"),("Address","address"),("ORCID","orcid")){
          if has(a.at(k,default:"")){block(width:100%,align(center,text(size:10pt,[#lab: #a.at(k)])))}
        }
        if a==corr{block(width:100%,align(center,text(size:10pt,[Corresponding author])))}
      }
      if has(g("author_note")){block(width:100%,text(size:10pt,g("author_note")))}
    }
  }
  let refs()={
    if has(s("bibliography")){
      heading-text([References])
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:10pt)
    }
  }
  if mode=="response"{title-block();sect([Response to reviewers],"response-to-reviewers");return}
  if mode=="supplement"{title-block();sect([Supporting material],"supplement");refs();return}
  title-block()
  {
    set text(size:9pt)
    set par(leading:1.35pt,spacing:1.35pt,justify:true)
    if has(s("abstract")){block(width:100%,below:6pt,[#strong[Abstract:] #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    pagebreak(weak:true)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:9pt,below:4pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  let safe(k)=if named{k}else{k+"-blind"}
  if has(s(safe("conflicts"))) or named{heading-text([Conflict of Interest]);s(safe("conflicts"))}
  if named and has(s("acknowledgements")) or has(s(safe("funding"))) or has(s(safe("data-availability"))) or has(s(safe("author-contributions"))){
    heading-text([Acknowledgments])
    if named{s("acknowledgements")}
    s(safe("funding"))
    s(safe("data-availability"))
    s(safe("author-contributions"))
  }
  if has(s(safe("ai-declaration"))) or named{heading-text([AI Disclosure]);s(safe("ai-declaration"))}
  refs()
  if mode=="complete"{
    sect([Supporting material],"supplement")
    sect([Response to reviewers],"response-to-reviewers")
  }
}
