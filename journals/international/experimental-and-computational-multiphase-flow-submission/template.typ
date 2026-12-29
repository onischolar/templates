#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let small-size=12pt
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  show footnote.entry: it=>context {
    if not query(<ecmf-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("ecmf-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("ecmf-table-note").step()
          context{
            let mark=numbering("a",counter("ecmf-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<ecmf-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<ecmf-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:10pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:54pt,right:54pt),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:(amount:0pt,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:10pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ #h(.5em)])
  show figure.caption:set text(size:small-size)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(kind:table):set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt); oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:small-size)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="supplement"{
    set page(columns:1)
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  if mode=="graphical-abstract"{
    section("graphical-abstract",[Graphical Abstract])
    return
  }
  if has(meta.title){block(width:100%,below:15.6pt,text(size:15pt,weight:"bold",meta.title))}
  if named{
    let all-units=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,below:10pt, {
        for (i,a) in authors.enumerate(){
          if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
          a.name
          let ids=units(a).map(u=>all-units.position(v=>v==u)+1)
          if ids.len()>0{super(ids.map(str).join(","))}
          if a.at("corresponding",default:false){super("✉")}
        }
      })
    }
    for (i,u) in all-units.enumerate(){block(emph([#(i+1). #u]))}
    for a in authors{
      if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[✉ ]} #a.name: #a.email])}
      for (k,l) in (("address","Address"),("present_address","Present address"),("orcid","ORCID"),("note","Note")){
        let v=a.at(k,default:"")
        if has(v) and v not in all-units{block([#a.name — #l: #v])}
      }
    }
    section("author-note",[Author Note])
    section("contact-details",[Contact Details])
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:0pt)
      let abstract-text={
        if mode=="main"{
          show footnote:f=>[(Footnote not permitted in abstract; retained in complete proof.)]
          show figure:f=>[(Figure or table not permitted in abstract; retained in complete proof.)]
          show table:f=>[(Table not permitted in abstract; retained in complete proof.)]
          show link: it=>if repr(it.dest).starts-with("<oni-ref-"){[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
          s("abstract")
        }else{s("abstract")}
      }
      heading(numbering:none)[Abstract]
      abstract-text
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,[#heading(numbering:none)[Keywords] #meta.keywords_list.join("; ")])
  }
  section("nomenclature",[List of symbols])
  slots.at("body",default:[])
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:8pt,below:3pt,sticky:true,[
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){[. ];h.body}
        ])
      }
      if majors.len()==0{block(width:100%,above:8pt,below:3pt,sticky:true,[Appendix])}
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{
          groups.push(current)
          current=()
        }
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let number=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{number+=1}
        let letter=numbering("A",calc.max(1,number))
        counter(math.equation).update(0)
        {
          set math.equation(numbering:i=>[(#letter#i)])
          group.join()
        }
      }
    }
  }
  if named{
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
    heading(numbering:none)[Declaration of competing interest]
    if has(s("competing-interests")){s("competing-interests")}
  }
  if has(s("supplementary-material-description")) or has(s("supplementary")){
    heading(numbering:none)[Electronic Supplementary Material]
    if has(s("supplementary-material-description")){s("supplementary-material-description")}
    if mode=="main" and has(s("supplementary")){notice([Electronic supplementary material is supplied in a separate PDF.])}
  }
  refs()
  section("graphical-abstract",[Graphical Abstract])
  if mode=="preview"{
    section("supplementary",[Electronic Supplementary Material])
    if named{section("cover-letter",[Cover Letter])}
  }else if named and has(s("cover-letter")){notice([Cover letter is supplied separately.])}
}
