#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:if g("font_style",d:"serif")=="sans"{latin-sans}else{latin-serif},size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(fill:none,align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set math.equation(numbering:"(1)")
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:15.6pt,strong(meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){block(width:100%,[#a.name: #a.address])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name: #a.present_address])}
        if has(a.at("note",default:"")){pair([Author note],[#a.name: #a.note])}
      }
      for a in contacts{block(width:100%,[#a.name - #a.at("email",default:"")])}
      if contacts.len()>0{block([#super("*") Corresponding author])}
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<bjnano-inline-note>).any(m=>m.value==e.note.location()) and not query(<bjnano-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let in-notes(content)={
    show footnote:f=>context{
      pdf.artifact([#metadata(f.location())<bjnano-inline-note>])
      [ (#f.body)]
    }
    content
  }
  let table-body(content)=context{
    let owner=here()
    counter("bjnano-local-table-note").update(0)
    {
      show footnote:f=>{
        counter("bjnano-local-table-note").step()
        context{
          let mark=numbering("a",counter("bjnano-local-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bjnano-table-note>#super(mark)]
        }
      }
      content
    }
    context for m in query(<bjnano-table-note>).map(x=>x.value).filter(x=>x.owner==owner){
      block(width:100%,above:4pt,[#super(m.mark) #m.body])
    }
  }
  let caption(p)=if p.number!=none{
    block(width:100%,sticky:p.above,[#strong([#p.number:]) #p.title])
  }else{p.captions}
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      caption(p)
      v(6pt,weak:true)
      table-body(p.body)
      if p.translated!=none{p.translated}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else if p.kind==image{
      p.words
      align(center,p.body)
      v(6pt,weak:true)
      caption(p)
      if p.translated!=none{p.translated}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[*Appendix #numbering("A",counter(heading).at(h.location()).first()).* #h.body])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    in-notes(a)
  }
  let supporting-info()={
    let detail=("supporting_filename","supporting_format","supporting_title").any(k=>has(g(k)))
    if detail or has(s("supporting-information")) or has(s("supplementary")){
      heading(numbering:none)[Supporting Information]
      if detail{
        block[*Supporting Information File 1*]
        pair([File name],g("supporting_filename"))
        pair([File format],g("supporting_format"))
        pair([Title],g("supporting_title"))
      }
      in-notes(s("supporting-information"))
      if has(s("supplementary")){block[Supporting information files are supplied separately.]}
    }
  }
  let supplement()={
    title()
    if has(g("supporting_title")){pair([Supporting Information File 1],g("supporting_title"))}
    in-notes(s("supplementary"))
    refs()
  }
  if mode=="title"{title();return}
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="graphical-abstract"{
    set page(width:15cm,height:5cm,margin:0pt,numbering:none)
    set image(width:15cm,height:5cm,fit:"contain")
    show figure:f=>f.body
    align(center+horizon,s("graphical-abstract"))
    return
  }
  if mode=="supplement"{supplement();return}
  title()
  field([Abstract],in-notes(s("abstract")))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.sorted().join("; "))}
  in-notes(s("body"))
  in-notes(s("tables"))
  in-notes(s("figures"))
  field([Conclusion],in-notes(s("conclusion")))
  field([Experimental],in-notes(s("experimental")))
  field([Ethics approval],safe("ethics-approval"))
  field([Consent],safe("consent"))
  field([Declaration of AI use],safe("ai-declaration"))
  appendix()
  supporting-info()
  field([Data Availability Statement],safe("data-availability"))
  if named{field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"))}
  field([Competing interests],safe("competing-interests"))
  if named{field([Author contributions],s("author-contributions"))}
  refs()
  if mode=="complete"{
    if has(s("graphical-abstract")){pagebreak(weak:true);field([Graphical abstract],s("graphical-abstract"))}
    if has(s("supplementary")){pagebreak(weak:true);title();in-notes(s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
