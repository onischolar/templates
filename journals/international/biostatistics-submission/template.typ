#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let parts=(s("appendix"),s("supplementary")).filter(has)
  let sec(title,value)={if has(value){heading(numbering:none,title);value}}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(unit).flatten().dedup()
  let refs()={if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:8.5pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}}}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:189mm,height:246mm,margin:(inside:18.8mm,outside:17.6mm,top:51pt,bottom:58pt),numbering:"1",number-align:top+right,
    header:context{let n=counter(page).get().first();if n>1 and has(g("short_title")){align(left,text(size:9pt,style:"italic",g("short_title")))}})
  set text(font:("Times New Roman", "TeX Gyre Termes")+latin-serif,size:8.5pt,lang:"en",region:"GB",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:1.5pt,spacing:2pt,first-line-indent:(amount:12pt,all:false),justify:true)
  set heading(numbering:"1.1.")
  show heading:set block(above:11pt,below:5pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:9pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(inset:3pt)
  set figure(gap:5pt)
  show regex("[!-~]{48,}"):v=>v.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let alt(c,title)={
    if c.func()==image{
      let a=c.at("alt",default:none)
      if a!=none and a!="" and a!=number-text(title){(a,)}else{(none,)}
    }else{
      let xs=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
      xs.map(x=>alt(x,title)).flatten()
    }
  }
  show figure.where(kind:image):f=>{
    let p=oni-parts(f)
    f
    let vals=alt(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
    let filled=vals.filter(v=>v!=none)
    if filled.len()>0{block(above:3pt,text(size:8pt,[*Alt text:* #filled.join("; ")]))}
    if vals.len()==0 or vals.any(v=>v==none){block(above:3pt,text(size:8pt)[*Alt text:* Add a distinct image description before submission.])}
  }
  let omitted=mode!="complete"
  show footnote:f=>if omitted{context{[ #metadata(f.location())<unprinted-note> (Footnote not permitted here; retained in complete proof.)]}}else{f}
  show footnote.entry:e=>context{if not query(<unprinted-note>).any(q=>q.value==e.note.location()){e}}
  set footnote.entry(separator:if omitted{none}else{line(length:40%)})
  let details()={
    if authors.len()==0{return}
    align(center,text(size:11pt,authors.map(a=>{
      let ids=unit(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",")
      let sign=ids+if a.at("corresponding",default:false){"*"}else{""}
      [#a.name#if sign!=""{super(sign)}]
    }).join(", ",last:" and ")))
    for (i,u) in all-units.enumerate(){align(center,[#super(str(i+1)) #emph(u)])}
    for a in authors{
      let values=(a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(has)
      if values.len()>0{block(above:3pt,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}: #values.join("; ")])}
    }
    s("author-note");s("contact-details")
  }
  let front(supp:false)={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if has(meta.title){block(sticky:true,above:10pt,below:8pt,align(center,text(size:21pt,weight:"bold",meta.title)))}
    if supp{align(center,text(size:12pt,weight:"bold")[Supplementary Materials])}
    details()
    if not supp{
      if named{heading(numbering:none)[Funding];if has(s("funding")){s("funding")};sec([Acknowledgements],s("acknowledgements"))}
      heading(numbering:none)[Conflict of interest]
      if has(safe("competing-interests")){safe("competing-interests")}
    }
  }
  let supp-content()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {
      let n=counter(heading).at(h.location())
      block(sticky:true,above:9pt,below:4pt,align(center,strong([Appendix #numbering("A",n.first()). #h.body])))
    }
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){s("appendix")}
    if has(s("supplementary")){block(above:8pt,sticky:true,strong[Supporting material]);s("supplementary")}
  }
  let labels(c)={
    if not has(c){return ()}
    let a=if c.at("label",default:none)!=none{(c.label,)}else{()}
    let children=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
    a+children.map(labels).flatten()
  }
  let supplemental-labels=parts.map(labels).flatten()
  let app-nodes=if has(s("appendix")){s("appendix").at("children",default:(s("appendix"),))}else{()}
  let app-heads=app-nodes.filter(e=>e.func()==heading and e.depth==1)
  show ref:r=>context{
    if r.target in supplemental-labels and mode not in ("complete","supplement"){
      let i=app-heads.position(h=>r.target in labels(h))
      if i!=none{[Appendix #numbering("A",i+1) (Supplementary Materials)]}else{[Supplementary material]}
    }else{
      let e=r.element
      if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
        link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])
      }else{r}
    }
  }
  if mode=="supplement"{
    front(supp:true);supp-content();refs();return
  }
  if mode=="cover-letter"{
    if named{block(text(size:14pt,meta.title));sec([Cover letter],s("cover-letter"));sec([AI use disclosure],s("ai-declaration"))}
    return
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    if p!=none{pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note))<bio-art>])}
  }
  if mode in ("figures","tables"){
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>art-data(f)
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none))<bio-art>])
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact((s("body"),s("figures"),s("tables")).filter(has).join())
    }
    context{
      for (i,p) in query(<bio-art>).map(m=>m.value).filter(x=>x.kind==if mode=="tables"{table}else{image}).enumerate(){
        if i>0{pagebreak(weak:true)}
        if p.kind==image{align(center,p.body)}
        if p.n!=none{block(sticky:p.kind==table,[*#p.supplement #p.n.* #if p.title!=none{p.title}])}
        if p.kind==table{p.body}
        if p.note!=none{p.note}
        if p.kind==image{let vals=alt(p.body,p.title);let filled=vals.filter(has);if filled.len()>0{[*Alt text:* #filled.join("; ")]};if vals.len()==0 or vals.any(v=>v==none){[*Alt text:* Add a distinct image description before submission.]}}
      }
    }
    return
  }
  front()
  if has(s("abstract")){heading(numbering:none)[Summary];s("abstract")}
  if meta.keywords_list.len()>0{block(above:5pt,[*Keywords:* #meta.keywords_list.sorted(key:lower).join("; ")])}
  slots.body
  s("figures");s("tables")
  sec([Data availability],safe("data-availability"))
  sec([AI use disclosure],safe("ai-declaration"))
  sec([Ethics approval],safe("ethics-approval"))
  if parts.len()>0{heading(numbering:none)[Supplementary Materials];[Supplementary materials are provided in a separate file.]}
  refs()
  if mode=="complete"{
    if parts.len()>0{pagebreak(weak:true);front(supp:true);supp-content()}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],s("cover-letter"))}
  }else if named and has(s("cover-letter")){[The cover letter is supplied separately.]}
}
