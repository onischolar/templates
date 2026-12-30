#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let result=slots
    for (original,safe) in (("data-availability","data-availability-blind"),("ethics-approval","ethics-approval-blind"),("ai-declaration","ai-declaration-blind")){
      if original in result{let _=result.remove(original)}
      if safe in result{result.insert(original,result.at(safe))}
    }
    result
  }else{slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let small-size=10pt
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:4pt,entry-spacing:0pt)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  show footnote.entry: it=>context {
    if not query(<ijpem-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("ijpem-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("ijpem-table-note").step()
          context{
            let mark=numbering("a",counter("ijpem-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<ijpem-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<ijpem-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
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
  show figure.where(kind:image):set figure(supplement:[Figure])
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
  let alt-values(c,title)={
    if c.func()==image{
      let a=c.at("alt",default:none)
      if a!=none and a!="" and a.replace(regex("[[:space:]]+")," ")!=title.replace(regex("[[:space:]]+")," "){(a,)}else{(none,)}
    }else{
      let xs=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
      xs.map(x=>alt-values(x,title)).flatten()
    }
  }
  show figure.where(kind:image):f=>{
    let p=oni-parts(f)
    f
    let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let vals=alt-values(if p==none{f.body}else{p.body},if title==none{""}else{number-text(title)})
    let words=vals.filter(v=>v!=none)
    if words.len()>0{block(above:3pt,[*Alt text:* #words.join("; ")])}
    if words.len()==0 or vals.any(v=>v==none){block(above:3pt,[*Alt text:* Add a distinct description of this figure before submission.])}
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
    if named{if has(s("cover-letter")){s("cover-letter")};section("ai-declaration",[AI disclosure])}
    return
  }
  if mode=="supplement"{
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      block(text(weight:"bold",meta.title))
      [International Journal of Precision Engineering and Manufacturing-Green Technology]
      if named{
        authors.map(a=>a.name).join(", ")
        for a in authors.filter(x=>x.at("corresponding",default:false)){parbreak();[#a.name: #units(a).join("; ")#if has(a.at("email",default:"")){[; #a.email]}]}
      }
      parbreak()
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
  if named{section("ethics-approval",[Ethics approval]);section("patient-consent",[Patient consent]);section("trial-registration",[Clinical trial registration]);section("permissions",[Permissions])}
  if named and authors.len()>0{pagebreak(weak:true)}
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      let abstract-text={
        if mode=="main"{
          show parbreak: _=>[ ]
          show link: it=>if repr(it.dest).starts-with("<oni-ref-"){text(weight:"regular")[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
          s("abstract")
        }else{s("abstract")}
      }
      block(width:100%,strong[Abstract]);abstract-text
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,[#strong[Keywords]#parbreak()#meta.keywords_list.join(" · ")])
  }
  heading(numbering:none)[Highlights]
  if has(s("highlights")){s("highlights")}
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
  heading(numbering:none)[Data availability]
  if has(s("data-availability")){s("data-availability")}
  if named{
    for (k,label) in (("author-contributions",[Author contributions]),("funding",[Funding]),("competing-interests",[Conflicts of interest])){
      heading(numbering:none,label)
      if has(s(k)){s(k)}
    }
  }
  if not named{section("ethics-approval",[Ethics approval])}
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){parbreak();s("ai-declaration")}
  }
  refs()
  if mode=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];{show figure:f=>f.body;s("graphical-abstract")}}
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and (has(s("cover-letter")) or has(s("ai-declaration"))){pagebreak(weak:true);heading(numbering:none)[Cover Letter];if has(s("cover-letter")){s("cover-letter")};section("ai-declaration",[AI disclosure])}
  }else{
    if has(s("graphical-abstract")){notice([Graphical abstract is supplied separately.])}
    if has(s("supplementary")){notice([Supplementary material is supplied separately.])}
    if named and (has(s("cover-letter")) or has(s("ai-declaration"))){notice([Cover letter is a separate submission item.])}
  }
}
