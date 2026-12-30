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
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:15.6pt,entry-spacing:0pt)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  show footnote.entry: it=>context {
    if not query(<astrodyn-abstract-note>).any(m=>m.value==it.note.location()) and not query(<astrodyn-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("astrodyn-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("astrodyn-table-note").step()
          context{
            let mark=numbering("a",counter("astrodyn-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<astrodyn-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<astrodyn-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  set page(paper:"a4",margin:(x:.75in,y:1in),numbering:"1",number-align:bottom+center,header:align(left,emph[Astrodynamics]))
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:(amount:12pt,all:false))
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","preview"){"1"}else{none},numbering-scope:"document")
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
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
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt); oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  show table:set text(size:small-size)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:small-size)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="graphical-abstract"{
    set page(paper:"a4",margin:1in,columns:1,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
    return
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,header:none,numbering:none)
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
  if has(meta.title){block(width:100%,below:12pt,text(size:15pt,weight:"bold",meta.title))}
  if named and authors.len()>0{
    let affs=authors.map(units).flatten().dedup()
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let ix=units(a).map(u=>affs.position(x=>x==u)+1)
        if ix.len()>0{super(ix.map(str).join(","))}
        if a.at("corresponding",default:false){super[✉]}
      }
    })
    for (i,u) in affs.enumerate(){block(emph[#(i+1). #u])}
    for a in authors{
      let values=(a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(v=>has(v) and v not in units(a))
      if values.len()>0{block([#if a.at("corresponding",default:false){[✉ ]}#a.name: #values.join("; ")])}
    }
  }
  if named and has(s("author-note")){s("author-note")}
  if named and has(s("contact-details")){s("contact-details")}
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      let abstract-text={
        if mode=="main"{
          show parbreak: _=>[ ]
          show figure.where(kind:image): _=>pdf.artifact(text(weight:"regular")[(Figure not permitted in abstract; retained in complete proof.)])
          show figure.where(kind:table): _=>pdf.artifact(text(weight:"regular")[(Table not permitted in abstract; retained in complete proof.)])
          show table: _=>pdf.artifact(text(weight:"regular")[(Table not permitted in abstract; retained in complete proof.)])
          show footnote:f=>context {
            [#metadata(f.location())<astrodyn-abstract-note>]
            text(weight:"regular")[ (Footnote not permitted in abstract; retained in complete proof.)]
          }
          show link: it=>if repr(it.dest).starts-with("<oni-ref-"){text(weight:"regular")[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
          show regex("\\[\\d+(?:(?:,|–|-)\\s*\\d+)*(?:,\\s*(?:p|pp)\\.\\s*\\d+(?:–\\d+)?)?\\]"): _=>text(weight:"regular")[(Numbered reference-like text retained in complete proof.)]
          s("abstract")
        }else{s("abstract")}
      }
      block(width:100%,strong[Abstract]);abstract-text
    })
  }
  if mode=="main"{counter(footnote).update(0)}
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,[#strong[Keywords]#parbreak()#meta.keywords_list.join(" · ")])
  }
  section("nomenclature",[Nomenclature])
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
    if has(s("acknowledgements")) or has(s("funding")){
      heading(numbering:none)[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
    heading(numbering:none)[Declaration of competing interest]
    if has(s("competing-interests")){s("competing-interests")}
  }
  if has(s("supplementary-material-description")) or has(s("supplementary")){
    heading(numbering:none)[Electronic Supplementary Material]
    if has(s("supplementary-material-description")){s("supplementary-material-description")}
    if has(s("supplementary")){notice([Supporting material is supplied separately.])}
  }
  refs()
  if named{
    {
      heading(numbering:none)[Author biography]
      set text(size:small-size)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>align(left,f.body)
      s("biography")
      s("author-biographies")
    }
  }
  heading(numbering:none)[Graphical table of contents]
  if has(s("graphical-abstract")){{show figure:set figure(numbering:none);show figure:f=>f.body;s("graphical-abstract")}}
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }else{
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}
