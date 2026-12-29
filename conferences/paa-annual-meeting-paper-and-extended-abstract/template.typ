#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let output=g("output",d:"complete")
  let complete=output=="complete"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption.where(position:top):set block(below:5pt)
  show figure.caption:set text(size:11pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:4pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let affils(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let identities()=if named{
    for a in authors{
      block(strong(a.name))
      let units=affils(a)
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("degree",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(v){block(v)}}
    }
    field("Presenting author:",g("presenter"))
  }
  let appendices()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let extras()={
    if named{section("funding","Funding");section("acknowledgements","Acknowledgements");section("competing-interests","Disclosures")}
    else{section("competing-interests-blind","Disclosures")}
    section("tables","Tables")
    section("figures","Figures")
    appendices()
    section("supplementary","Supplementary material")
  }
  if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let paper=output=="paper" or output=="extended"
  if named{identities()}
  if output=="abstract" or complete{
    notice([PAA requires a separate short abstract of up to 150 words. Enter it in the submission system.])
    section("abstract","Short abstract")
  }
  if paper and has(s("abstract")){section("abstract","Abstract")}
  if meta.keywords_list.len()>0{field("Keywords:",meta.keywords_list.join("; "))}
  if complete or paper{
    if output=="extended"{notice([Extended abstract: 2–4 pages including tables. Include the research question and theory, data, research methods and preliminary findings.])}
    if complete{notice([Submit the short abstract separately from either the extended abstract (2–4 pages including tables) or the completed paper.])}
    if has(s("body")){s("body")}
    bib()
    extras()
  }else if ("body","bibliography","bib_manual","figures","tables","appendix","supplementary").any(k=>has(s(k))){
    notice([The full paper, references and additional material remain in the extended abstract, complete paper or checking copy.])
  }
  if (has(g("session_first")) or has(g("session_second")) or has(g("poster_preference")) or named and has(g("author_countries"))){
    if output=="abstract" or complete{
      heading[Submission system details]
      field("First session:",g("session_first"))
      field("Second session:",g("session_second"))
      field("Poster consideration:",g("poster_preference"))
      if named{field("Author countries:",g("author_countries"))}
    }else{notice([Session choices and author country information are entered in the submission system using the short abstract export.])}
  }
}
