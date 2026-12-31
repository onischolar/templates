#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let private(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:9pt,spacing:6pt,first-line-indent:12pt,justify:true)
  set heading(numbering:(..ns)=>numbering(("I.","A.","1.","a.").at(calc.min(ns.pos().len(),4)-1),ns.pos().last()))
  show heading:set text(font:latin-sans,size:12pt,weight:"bold")
  show heading:set block(above:15pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[FIG.])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.caption.where(position:top):set block(width:100%,sticky:true)
  set table(inset:4pt,align:left+top)
  // All ordinary text footnotes become inline text, as required; table notes retain a separate letter-labeled row below the table.
  show footnote:f=>[ (#f.body)]
  show footnote.entry:_=>none
  let table-notes(body,id,note:none)={
    counter("apb-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("apb-table-note").step()
        context{let mark=numbering("a)",counter("apb-table-note").get().first());[#super(mark)#metadata((id:id,mark:mark,body:f.body))<apb-table-note>]}
      };body}
      if note!=none{block(note)}
      for item in query(<apb-table-note>).filter(m=>m.value.id==id){block(width:100%,above:3pt,text(size:10pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-notes(p.body,f.location(),note:p.note)
    oni-figure-layout((..p,body:body,note:none,footnotes:none))
  }
  let sec(label,x,required:false,level:1)=if has(x) or required{heading(numbering:none,level:level,label);x;parbreak()}
  let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let affiliations=a.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:9pt,text(font:latin-sans,weight:"bold",size:14pt,meta.title))}
  let front()={
    set par(first-line-indent:0pt,justify:false)
    title()
    if named{
      if a.len()>0{a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(affiliations.position(v=>v==u)+1)).join(","))}]).join([, ],last:[ and ]);parbreak()}
      for (i,u) in affiliations.enumerate(){[#super(str(i+1)) #emph(u)];parbreak()}
      if has(s("title-note")){[*Note:* #s("title-note")];parbreak()}
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      if contacts.len()==0{contacts=a.filter(x=>has(x.at("email",default:""))).slice(0,calc.min(1,a.filter(x=>has(x.at("email",default:""))).len()))}
      for (i,x) in contacts.enumerate(){if has(x.at("email",default:"")){[#super(numbering("a)",i+1)) Electronic mail: #x.email];parbreak()}}
      if has(g("correspondence_address")){g("correspondence_address");parbreak()}
      for x in a{if has(x.at("present_address",default:"")){[Present address (#x.name): #x.present_address];parbreak()}}
      s("author-notes")
    }
    if has(s("abstract")){block(width:100%,above:12pt,below:9pt,s("abstract"))}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")]}
  }
  // Move the complete semantic Methods section with its labels and descendants, rather than reconstructing a heading.
  let body-raw=s("body")
  let nodes=if has(body-raw){body-raw.at("children",default:(body-raw,))}else{()}
  let rest=()
  let methods=()
  let in-methods=false
  for item in nodes{
    if item.func()==heading and item.depth==1{
      let word=lower(number-text(item.body))
      in-methods=word in ("methods","materials and methods","experimental methods","methodology","experimental section")
    }
    if in-methods{methods.push(item)}else{rest.push(item)}
  }
  let body()={
    rest.join()
    sec([CONCLUSION],s("conclusion"))
    if methods.len()>0{methods.join();s("methods");parbreak()}
    else{sec([METHODS],s("methods"),required:true)}
  }
  let reference-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:5pt)}else{s("bib_manual")}
  }
  let declarations()={
    sec([SUPPLEMENTARY MATERIAL],s("supplementary-material"))
    if mode=="main" and has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if named and mode=="main" and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    if named{sec([ACKNOWLEDGMENTS],s("acknowledgements"))}
    heading(numbering:none)[AUTHOR DECLARATIONS]
    let coi=if has(private("competing-interests")){private("competing-interests")}else if g("conflict_status")=="none"{[The authors have no conflicts to disclose.]}
    let ethics=if has(private("ethics-approval")){private("ethics-approval")}else if g("ethics_status")=="none"{[Ethics approval not required.]}
    sec([Conflict of Interest],coi,level:2,required:true)
    sec([Ethics Approval],ethics,level:2,required:true)
    if named{sec([Author Contributions],s("author-contributions"))}
    sec([AI use disclosure],private("ai-declaration"),level:2)
    sec([DATA AVAILABILITY],private("data-availability"),required:true)
  }
  let appendices()=if has(s("appendix")){
    let doc=s("appendix")
    let items=doc.at("children",default:(doc,))
    let n=0
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])
    if not items.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];n=1;counter(heading).update(1)}
    for e in items{
      if e.func()==heading and e.depth==1{n+=1;counter(math.equation).update(0);e}
      else{let i=calc.max(1,n);set math.equation(numbering:k=>[(#numbering("A1",i,k))]);e}
    }
  }
  let image-alt(x)={
    if x.func()==image{return x.alt}
    if x.has("children"){for y in x.children{let v=image-alt(y);if has(v){return v}}}
    if x.has("body"){return image-alt(x.body)}
  }
  let caption-alt(f)={
    let cap=if f.caption!=none{number-text(f.caption.body)}else{""}
    let v=f.at("alt",default:none)
    if not has(v) or v==cap{v=image-alt(f.body)}
    if has(v) and v!=cap{v}
  }
  let capture-alt(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let v=caption-alt(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,alt:v))<apb-alt-item>])
    }
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:_=>none
    pdf.artifact(content)
  }
  let alt-list()=context{
    heading(numbering:none)[Alt-text list]
    for item in query(<apb-alt-item>){
      let p=item.value
      let label=if p.kind==image{[Figure #p.n]}else{[Table #p.n]}
      block(width:100%,[#strong(label): #if has(p.alt){p.alt}else{[Alt text not supplied.]}])
    }
    if has(s("alt-text")){sec([Additional alt text],s("alt-text"))}
  }
  let supplementary()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)")
    show figure:f=>context{
      let p=oni-parts(f)
      let v=caption-alt(f)
      let alt-line=block(width:100%,above:3pt,below:3pt,[*Alt text:* #if has(v){v}else{[Alt text not supplied.]}])
      if p==none{f;alt-line}
      else if f.kind==table{oni-figure-layout((..p,body:table-notes(p.body,f.location(),note:p.note),note:none,footnotes:none,captions:p.captions+alt-line))}
      else{oni-figure-layout((..p,captions:p.captions+alt-line))}
    }
    sec([SUPPLEMENTARY MATERIAL],s("supplementary"))
  }
  if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="alt-text"{capture-alt({body();appendices()});alt-list()}
  else if mode=="supplement"{title();supplementary();reference-list()}
  else{
    front()
    if has(body-raw) or has(s("methods")){pagebreak(weak:true)}
    body()
    declarations()
    appendices()
    reference-list()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplementary()}
      if has(s("alt-text")){pagebreak(weak:true);sec([Additional alt text],s("alt-text"))}
      if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],s("cover-letter"))}
    }else if has(s("alt-text")){[The alt-text list is supplied separately.];parbreak()}
  }
}
