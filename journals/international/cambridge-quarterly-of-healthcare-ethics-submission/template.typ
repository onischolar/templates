#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let avail(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:12pt,below:8pt,sticky:true,{set text(size:12pt);set par(first-line-indent:0pt);if h.level<=2{strong(h.body)}else{emph(h.body)}})
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  let sec(k,h)=if avail(k){heading(numbering:none,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    for a in au{
      block([#a.name])
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (k,label) in (("address","Mailing address"),("department","Department"),("email","Email"),("phone","Tel"),("fax","Fax"),("orcid","ORCID"),("present_address","Present address")){
        if has(a.at(k,default:"")){block([#label: #a.at(k)])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sec("contact-details",[Contact details])
  }
  let titlepage()={title();if named{
    block([#g("article_type",d:"Research Article")])
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    identity()
    if avail("acknowledgements") or avail("funding"){footnote(numbering:n=>"")[Acknowledgments: #s("acknowledgements") #s("funding")]}
  }}
  let contributors()=if named{sec("biography",[Contributors])}
  let nc=counter("cqhe-endnote")
  show footnote.entry:e=>context{
    if not query(<cqhe-note>).any(m=>m.value.origin==e.note.location()){e}
  }
  let endnoted(body)={
    show footnote:f=>context{
      nc.step()
      context{let i=nc.get().first();[#metadata((index:i,body:f.body,origin:f.location()))<cqhe-note>#link(label("cqhe-note-"+str(i)),super(str(i)))]}
    }
    body
  }
  let notes()=context{
    let items=query(<cqhe-note>).map(m=>m.value)
    if items.len()>0 or avail("notes"){
      heading(numbering:none)[Notes]
      for e in items{block(width:100%,[#metadata(none)#label("cqhe-note-"+str(e.index))#e.index. #e.body])}
      if avail("notes"){s("notes")}
    }
  }
  let refs()=if avail("bibliography") or avail("bib_manual"){
    heading(numbering:none)[References]
    if avail("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declaration()={
    heading(numbering:none)[Conflicts of interest]
    if named and avail("conflicts"){s("conflicts")}
    else if not named and avail("conflicts-blind"){s("conflicts-blind")}
    else if g("no_conflicts",d:false){[The author(s) declare none.]}
  }
  let appendix()=if avail("appendix"){
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>context block(width:100%,above:12pt,below:8pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    s("appendix")
  }
  if mode=="title"{titlepage();return}
  if mode=="contributors"{title();contributors();return}
  if mode=="cover"{titlepage();if named{sec("cover-letter",[Cover letter])};return}
  if mode=="supplement"{title();endnoted(s("supplement"));notes();return}
  if named{titlepage();pagebreak(weak:true)}
  title()
  endnoted({
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    s("body");s("figures");s("tables")
    sec(if named{"ethics"}else{"ethics-blind"},[Ethics])
    sec(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI disclosure])
    appendix()
  })
  notes()
  refs()
  declaration()
  if mode=="complete"{contributors();sec("supplement",[Supplementary material]);if named{sec("cover-letter",[Cover letter])}}
  else{
    if named and avail("biography"){block([Contributor biographies are supplied separately.])}
    if avail("supplement"){block([Supplementary material is supplied separately.])}
  }
}
