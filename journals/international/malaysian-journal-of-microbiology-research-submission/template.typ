#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let main=m("export_mode",d:"main")=="main"
  let font=if m("font_face",d:"Arial")=="Times New Roman"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
  let lead=15.6pt
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if main and m("line_numbers",d:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:28pt,below:15.6pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:28pt,below:15.6pt,strong(upper(h.body)))
  show heading.where(level:3).or(heading.where(level:4)):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  let sec(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let pair(t,c)=if has(c){[#strong(t) #c];parbreak()}
  let names=m("author_surnames").replace("; ",";").split(";")
  let author-name(a,i)={
    let surname=names.at(i,default:"")
    let parts=if has(surname){a.name.split(surname)}else{()}
    if parts.len()==2{[ #parts.first()#underline(surname)#parts.last() ]}else{a.name}
  }
  if not main{
    set par.line(numbering:none)
    if has(meta.title){strong(meta.title);parbreak()}
    sec([Cover letter],s("cover-letter"))
    sec([Suggested peer reviewers],s("suggested-reviewers"))
    return
  }
  if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  if named{
    for (i,a) in authors.enumerate(){
      [#author-name(a,i)#if a.at("corresponding",default:false){[\*]}];parbreak()
      if aff(a).len()>0{aff(a).join("; ");parbreak()}
      if has(a.at("email",default:"")){[Email: #a.email];parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
    }
    if has(m("author_contacts")){m("author_contacts");parbreak()}
  }
  if meta.keywords_list.len()>0{pair([Keywords:],meta.keywords_list.join(", "))}
  let parts=(s("abstract-aims"),s("abstract-methods"),s("abstract-results"),s("abstract-conclusions"))
  if has(s("abstract")) or parts.any(has){
    pagebreak(weak:true)
    heading(numbering:none)[ABSTRACT]
    if has(s("abstract")){s("abstract");parbreak()}
    pair([Aims:],parts.at(0))
    let methods=parts.slice(1,3).filter(has)
    if methods.len()>0{pair([Methodology and Results:],methods.join(parbreak()))}
    pair([Conclusion, Significance and Impact of Study:],parts.at(3))
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("mjm-asset-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<mjm-art>])
  }
  let collect(c,origin:true)={
    show figure:f=>if f.kind in (image,table){record(f)}else{f}
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,n:none))<mjm-art>])
    if origin{c}else{pdf.artifact(c)}
  }
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<mjm-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let sup=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if sup!=none{[#sup ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  if has(s("body")){collect(s("body"))}
  if has(s("figures")){collect(s("figures"))}
  if has(s("tables")){collect(s("tables"))}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{sec([ACKNOWLEDGEMENTS],a.join(parbreak()))}
  }
  if named and (has(s("cover-letter")) or has(s("suggested-reviewers"))){block(above:8pt,below:8pt)[Cover letter and suggested reviewers are submitted separately. Select Export file → Cover letter.]}
  if has(s("bibliography")){heading(numbering:none)[REFERENCES];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}
  context for x in query(<mjm-art>).map(q=>q.value){
    pagebreak(weak:true)
    if x.n==none{x.body;continue}
    pdf.artifact([#metadata(none)#dest(x.kind,x.n)])
    let caption=block(width:100%,sticky:x.kind==table,above:6pt,below:6pt,[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}])
    if x.kind==table{caption;x.body}else{align(center,x.body);caption}
    if x.translated!=none{x.translated;parbreak()}
    if x.note!=none{x.note;parbreak()}
    x.footnotes
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,above:28pt,below:15.6pt,strong([#counter(heading).display(h.numbering). #h.body]))
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let run=()
    let parts=s("appendix").at("children",default:(s("appendix"),))
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{
        part(run);run=();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);x
      }else{run.push(x)}
    }
    part(run)
  }
}
