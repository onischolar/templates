#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:21.25pt,right:0pt))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:25mm,top:30mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:21.3pt,leading:3.87pt,spacing:3.87pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt)
  show footnote.entry: it=>context {
    if not query(<sheji-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("sheji-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("sheji-table-note").step()
          context{
            let mark=numbering("a",counter("sheji-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<sheji-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<sheji-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }

  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  set table(inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt); oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }

  let title()={
    block(width:100%,above:0pt,below:4pt,text(size:18pt,weight:"bold",meta.title))
    if has(g("subtitle")){block(width:100%,below:12pt,text(size:18pt,g("subtitle")))}
  }
  let identity()={
    if named{
      let affs=authors.map(units).flatten().dedup()
      block(width:100%,above:6pt,below:10pt,{set par(leading:8.7pt);text(size:12pt,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          let marks=units(a).map(u=>affs.position(v=>v==u)+1)
          if marks.len()>0{super(marks.map(n=>numbering("a",n)).join(","))}
          if a.at("corresponding",default:false){super("*")}
        }
      })})
      for (i,u) in affs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{
        if a.at("corresponding",default:false) or ("address","email","phone","present_address","orcid","note").any(k=>has(a.at(k,default:""))){block([#strong(a.name)#if a.at("corresponding",default:false){[ (corresponding author)]}])}
        for (k,l) in (("address","Address"),("email","Email"),("phone","Telephone"),("present_address","Present address"),("orcid","ORCID"),("note","Author note")){
          let v=a.at(k,default:"")
          if has(v) and v not in units(a){block([#l: #v])}
        }
      }
      s("author-note");s("present-address")
      sec([Funding],"funding")
      sec([Acknowledgments],"acknowledgements")
    }
  }
  let title-page()={
    set page(margin:1in)
    set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt,justify:false)
    title()
    identity()
  }
  let separate(t,k,priv:false)={
    title()
    heading(numbering:none,t)
    if not priv or named{
      if k=="competing-interests" and named{
        if has(g("declaration_date")){block([Date: #g("declaration_date")])}
        if authors.len()>0{block([Author names: #authors.map(a=>a.name).join(", ")])}
      }
      s(k)
    }
  }
  if mode=="title-page"{title-page();return}
  if mode=="highlights"{separate([Highlights],"highlights");return}
  if mode=="biographies"{separate([Author biographies],"author-biography",priv:true);return}
  if mode=="declaration"{separate([Declaration of interest],"competing-interests",priv:true);return}
  if mode=="cover-letter"{separate([Cover letter],"cover-letter",priv:true);return}
  if mode=="supplement"{separate([Supplementary material],"supplementary");if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:11pt,leading:3.55pt,entry-spacing:3.55pt,hanging-indent:21.25pt)}else{s("bib_manual")};return}
  if mode=="complete"{title-page();pagebreak(weak:true)}
  title()
  if named and authors.len()>0{block(width:100%,above:6pt,below:10pt,authors.map(a=>a.name).join(", "))}
  if has(s("abstract")){block(width:100%,above:8pt,below:10pt,{set par(first-line-indent:0pt);strong[Abstract];parbreak();s("abstract")})}
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:10pt,{set par(first-line-indent:0pt);strong[Keywords];for k in meta.keywords_list{parbreak();k}})}
  s("body")
  if named{sec([Author contributions],"author-contributions")}
  if has(safe("data-availability")){heading[Data availability];safe("data-availability")}
  if has(safe("ai-declaration")){heading[Declaration of generative AI and AI-assisted technologies];safe("ai-declaration")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3.55pt,entry-spacing:3.55pt,hanging-indent:21.25pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let groups=()
    let current=()
    for n in nodes{
      if n.func()==heading and n.depth==1 and current.len()>0{groups.push(current);current=()}
      current.push(n)
    }
    if current.len()>0{groups.push(current)}
    let number=0
    for group in groups{
      if group.first().func()==heading and group.first().depth==1{number+=1}
      let letter=numbering("A",calc.max(1,number))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        show figure.where(kind:image):set figure(numbering:n=>[#letter.#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter.#n])
        set math.equation(numbering:n=>[(#letter.#n)])
        group.join()
      }
    }
  }
  let extras=(("highlights","Highlights",false),("author-biography","Author biographies",true),("competing-interests","Declaration of interest",true),("cover-letter","Cover letter",true),("supplementary","Supplementary material",false))
  for (k,l,priv) in extras{
    if has(s(k)) and (not priv or named){
      if mode=="complete"{pagebreak(weak:true);separate(l,k,priv:priv)}
      else{block([#l #if k in ("highlights","author-biography"){[are]}else{[is]} supplied separately.])}
    }
  }
  if mode=="main" and named and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-note")) or has(s("present-address"))){block([Author information, funding and acknowledgments are supplied on the separate title page.])}
}
