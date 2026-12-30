#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let sans=("Arial Nova","Arial")+latin-sans
  let cond=("Arial Nova Cond","Arial Narrow","Arial")+latin-sans
  let lead=2.9pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:27.99mm,right:29.47mm,top:20.3mm,bottom:24.52mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:14.2pt,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  let hn(h)=context{if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}}
  show heading:h=>block(width:100%,sticky:true,above:if h.depth==1{20pt}else if h.depth==2{18pt}else{12pt},below:if h.depth==1{6pt}else{3pt},{
    set text(font:sans,size:if h.depth==1{14pt}else if h.depth==2{11pt}else{10pt},weight:"bold")
    set par(first-line-indent:0pt,justify:false)
    hn(h);h.body
  })
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(font:("Arial",)+latin-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
  set table(align:left+top,inset:4pt)
  show table:set text(font:("Arial",)+latin-sans,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
  show:oni-figures
  let title()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:8pt,text(font:sans,size:16pt,weight:"bold",[International Journal of Serious Games]))
    block(width:100%,below:4pt,text(size:10pt,[ISSN: 2384-8766]))
    line(length:100%,stroke:.5pt)
    if has(g("article_type")){block(width:100%,below:4pt,text(font:sans,size:11pt,g("article_type")))}
    if has(meta.title){block(width:100%,above:12pt,below:12pt,sticky:true,text(font:cond,size:18pt,weight:"bold",hyphenate:false,meta.title))}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,justify:false)
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let orgs=au.map(units).flatten().dedup()
    if au.len()>0{block(width:100%,below:4pt,text(size:10pt,[#au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", ")]))}
    for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt,style:"italic",[#super(str(i+1)) #u]))}
    for a in au{
      if ("email","address","phone","orcid","present_address").any(k=>has(a.at(k,default:""))){
        block(width:100%,text(size:9pt,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for (label,k) in (("Email","email"),("Address","address"),("Tel.","phone"),("ORCID","orcid"),("Present address","present_address")){if has(a.at(k,default:"")){[; #label: #a.at(k)]}}]))
      }
    }
    if has(g("correspondence_address")){block(width:100%,text(size:9pt,[*Correspondence:* #g("correspondence_address")]))}
  }
  let abstract()=if has(s("abstract")) or meta.keywords_list.len()>0{
    line(length:100%,stroke:.5pt)
    grid(columns:(120.4pt,1fr),gutter:8pt,align:(left+top,left+top),
      grid.cell(x:0,y:0,{set text(size:9pt);set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false);if meta.keywords_list.len()>0{strong[Keywords:];parbreak();meta.keywords_list.join(parbreak())}}),
      grid.cell(x:1,y:0,{set text(size:10pt);set par(first-line-indent:0pt,leading:2.65pt,spacing:2.65pt,justify:true);if has(s("abstract")){block(width:100%,below:6pt,text(font:cond,size:11pt,weight:"bold",[Abstract]));s("abstract")}}))
    line(length:100%,stroke:.5pt)
  }
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let paired(k,h)=if has(safe(k)){heading(numbering:none,outlined:false,h);safe(k);parbreak()}
  let disclosures()={sec("acknowledgements",[Acknowledgements],allow:named);paired("conflicts",[Declaration of Interest]);paired("funding",[Funding])}
  let cover()={
    title();identity()
    sec("cover-letter",[Cover letter],allow:named)
    paired("conflicts",[Competing interests])
    paired("funding",[Funding information])
    sec("permissions",[Permission for copyrighted material],allow:named)
    sec("unpublished-citations",[Unpublished work citations],allow:named)
    sec("previous-submissions",[Previous submissions],allow:named)
    sec("submission-confirmation",[Submission confirmation],allow:named)
    sec("prior-work",[Relationship to prior work],allow:named)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.65pt,entry-spacing:2.65pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:6pt,sticky:true,text(font:sans,size:14pt,weight:"bold",[Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n));set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  if mode=="title-page"{title();identity();disclosures();return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  title();identity();abstract()
  s("body");s("figures");s("tables")
  disclosures()
  refs();appendix()
  if mode=="complete"{
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
    if named and ("cover-letter","permissions","unpublished-citations","previous-submissions","submission-confirmation","prior-work").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
