#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("competing-interests","consent","ai-declaration","data-availability","ethics-approval"){
      if k in out{let _=out.remove(k)}
      if k+"-blind" in out{out.insert(k,out.at(k+"-blind"))}
    }
    out
  }
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let dbl=g("double_spacing",d:true)
  let lead=if dbl{15.6pt}else{1.8pt}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:11pt)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  let section(k,label,always:false)={
    if always or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in authors{
      strong(a.name)
      parbreak()
      if units(a).len()>0{units(a).join("; ");parbreak()}
      for (k,label) in (("email","E-mail"),("orcid","ORCID"),("address","Address"),("present_address","Present address"),("note","Author note")){
        if has(a.at(k,default:"")){[#label: #a.at(k)];parbreak()}
      }
    }
    for (k,label) in (("author-note",[Author note]),("contact-details",[Contact details]),("biography",[Biographical notes]),("author-biographies",[Author biographies]),("acknowledgements",[Acknowledgements]),("funding",[Funding])){section(k,label)}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1em)
  }
  if mode=="author-details"{title();identity();return}
  if mode=="cover-letter"{title();if named and has(s("cover-letter")){s("cover-letter")};return}
  if mode=="supplement"{title();section("supplementary",[Supplementary Material]);refs();return}
  let note-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:f.body))<endnote-record>#link(label("endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let notes=query(<endnote-record>).map(x=>x.value)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in notes{block(width:100%,[#metadata(none)#label("endnote-"+str(n.index)) #super(str(n.index)) #n.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let art-item(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:if p!=none{p.footnotes})
    pdf.artifact([#metadata(item)<ind-artwork>])
  }
  let collect(doc)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      context block(width:100%,above:5pt,below:5pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} appears at the end of the manuscript.])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<ind-artwork>#block(width:100%,[The table appears at the end of the manuscript.])])
    doc
  }
  let replay(kind,legends:false)=context{
    let items=query(<ind-artwork>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0 or (legends and has(s("figure-legends"))){heading(numbering:none,if kind==table{[Tables]}else if legends{[Figure captions]}else{[Figures]})}
    for x in items{
      let cap=if has(x.num) or has(x.title){block(width:100%,sticky:kind==table,above:6pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if legends{cap}
      else if kind==table{cap;x.body}
      else{if has(x.num){block(width:100%,sticky:true,[Figure #x.num])};align(center,x.body)}
      if (kind==table or legends){
        if has(x.translated){x.translated}
        if has(x.note){x.note}
        if has(x.footnotes){x.footnotes}
      }
      parbreak()
    }
    if legends and has(s("figure-legends")){s("figure-legends")}
  }
  title()
  if named{identity()}
  collect({
    if has(s("abstract")){section("abstract",[Abstract])}
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    slots.at("body",default:[])
    if has(s("appendix")){
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>context block(width:100%,above:10pt,below:6pt,sticky:true,[
          Appendix #numbering("A",counter(heading).at(h.location()).first()) #h.body
        ])
        let a=s("appendix")
        if not (if a.has("children"){a.children}else{(a,)}).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
        a
      }
    }
    for (k,label,always) in (("competing-interests",[Conflicts of interest declaration],true),("consent",[Informed consent declaration],false),("ethics-approval",[Ethics approval],false),("ai-declaration",[AI use declaration],false),("data-availability",[Data availability],false)){section(k,label,always:always)}
    s("tables")
    s("figures")
  })
  refs()
  endnotes()
  replay(table)
  replay(image,legends:true)
  replay(image)
  if mode=="complete"{
    section("supplementary",[Supplementary Material])
    if named{section("cover-letter",[Cover Letter])}
  }else{
    if has(s("supplementary")){[(Supplementary material is supplied separately.)]}
    if named and has(s("cover-letter")){[(Cover letter is a separate submission item.)]}
  }
}
