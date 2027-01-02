#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let mode=g("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:99.25pt,bottom:85.05pt,x:68.05pt),
    numbering:"1",number-align:bottom+center)
  set text(font:("Century",)+latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
  set heading(numbering:none)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):h=>[#strong(h.body) ]
  show heading.where(level:3):h=>[#text(h.body,weight:"regular",style:"italic") ]
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"[1]",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let pair(label,value)=if has(value){
    block(width:100%,above:4pt,below:3pt,[#strong(label): #value])
  }
  let section(label,value)=if has(value){heading(numbering:none,label);value}
  let front(detail:true)={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    block([#g("article_type",d:"Research Article")])
    block(width:100%,above:12pt,below:12pt,sticky:true,text(font:("Arial",)+latin-sans,size:14pt,weight:"bold",meta.title))
    if authors.len()>0{
      block(above:6pt,below:6pt,text(font:("Arial",)+latin-sans,size:12pt,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}]
      }).join([, ])))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("orcid",default:"")){pair([ORCID],a.name+" — "+a.orcid)}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
      }
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Correspondence address],g("correspondence_address"))
      if has(s("author-note")){s("author-note")}
    }
    if detail{
    pair([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    pair([Non-standard abbreviations],s("abbreviations"))
    pair([Word count],g("word_count"))
    pair([Abstract word count],g("abstract_word_count"))
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let body=s("appendix")
    let nodes=body.at("children",default:(body,))
    let cuts=nodes.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    if cuts.len()==0{heading[Additional material]}
    body
  }
  let capture(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<pja-art>])
      block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n appears at the end of the manuscript.])
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<pja-art>])
      block[Uncaptioned table appears at the end of the manuscript.]
    }
    content
  }
  let replay(kind)=context{
    set par(first-line-indent:0pt)
    let items=query(<pja-art>).map(m=>m.value).filter(p=>p.kind==kind)
    if items.len()>0{
      heading(numbering:none,if kind==image{[Figure legends]}else{[Tables]})
      for p in items{
        if kind==table and has(p.title){block(width:100%,sticky:true,above:6pt,below:4pt,[#strong([#p.supplement #p.n.]) #p.title])}
        align(center,p.body)
        if kind==image and has(p.title){block(width:100%,above:4pt,[#strong([#p.supplement #p.n.]) #p.title])}
        if has(p.translated){block(p.translated)}
        if has(p.note){block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement()=if has(s("supplementary")){heading(numbering:none)[Supplementary materials];s("supplementary")}
  if mode=="cover"{
    front(detail:false);section([Cover letter],s("cover-letter"));return
  }
  if mode=="supplement"{supplement();return}
  if mode=="graphical-abstract"{section([Graphical abstract],s("graphical-abstract"));return}
  front()
  if mode=="title"{return}
  pagebreak(weak:true)
  set par.line(numbering:if g("line_numbers",d:false){"1"}else{none},numbering-scope:"document",number-clearance:10pt)
  capture({oni-run-in-headings(s("body"),levels:(2,3));s("figures");s("tables");appendix()})
  section([Conflict of interest],safe("competing-interests"))
  if not meta.is_blind{section([Acknowledgements],s("acknowledgements"));section([Author contributions],s("author-contributions"));section([Funding],s("funding"))}
  section([Ethics],safe("ethics"))
  section([Data availability],safe("data-availability"))
  bib()
  section([List of Supplementary materials],s("supplementary-list"))
  if has(s("supplementary")) and mode=="main"{block[Supplementary materials are supplied as a separate file.]}
  replay(image)
  section([Additional figure legends],s("figure-legends"))
  replay(table)
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);section([Graphical abstract],s("graphical-abstract"))}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);section([Cover letter],s("cover-letter"))}
  }else if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
}
