#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,align(center,a.name))
      for v in a.at("affiliation_list",default:()){block(width:100%,align(center,v.name))}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Author note","author-note")
  }
  let declarations()={
    let fields=(("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Declaration of conflicting interests","conflicts"),("Funding","funding"),("Data availability","data-availability"))
    if named or fields.any(x=>present(x.at(1)+"-blind")) or present("ai-declaration-blind"){
      if named{
        section("Acknowledgments","acknowledgements")
        section("Author contributions","author-contributions")
      }
      heading(numbering:none,[Statements and Declarations])
      for (name,k) in fields{
        let key=if named{k}else{k+"-blind"}
        if named or present(key){
          heading(level:2,numbering:none,name)
          if present(key){s(key)}else{[Not applicable]}
          parbreak()
        }
      }
      section("AI disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    }
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    oni-run-in-headings(s("appendix"))
  }}
  if mode=="title"{title();ident();declarations()}
  else if mode=="repository"{title(t:[Repository methods]);title();s("supplement");refs()}
  else{
    title();ident();abstract()
    oni-run-in-headings(s("body"))
    s("figures")
    s("tables")
    declarations()
    section("Notes","notes")
    refs()
    appendix()
    if mode=="complete"{section("Repository methods","supplement")}
    else if present("supplement"){block(width:100%,[Detailed search methods and supporting materials are supplied separately in the repository.])}
  }
}
