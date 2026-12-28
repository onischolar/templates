#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  show: oni-figures.with(layout:p=>if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,left:25mm,right:25mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers")!=false and mode in ("main","complete"){"1"}else{none},numbering-scope:"page",number-align:left)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict=priv("competing-interests")
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let f=priv("funding")
  let fund=if has(f){f}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    set par(leading:2.9pt,spacing:8pt)
    if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
    for (k,label) in (("running_head",[Running head]),("word_count",[Word count]),("figure_count",[Figures]),("table_count",[Tables]),("box_count",[Boxes]),("reference_count",[References])){
      pair(label,g(k))
    }
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      for (k,label) in (("correspondence_orcid",[ORCID]),("correspondence_x",[X])){pair(label,g(k))}
    }
  }
  let abstract-page()={
    set par(leading:2.9pt,spacing:8pt)
    let rows=(("abstract-background",[Background and hypothesis]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    pair([Trial registration],priv("trial-registration"))
    pair([Dataset identifier],priv("dataset-identifier"))
    if ("key-known","key-adds","key-impact").any(k=>has(s(k))){
      heading(numbering:none,[Key learning points])
      for (k,l) in (("key-known",[What was known]),("key-adds",[This study adds]),("key-impact",[Potential impact])){
        field(l,s(k),level:2)
      }
    }
    pair([Keywords],meta.keywords_list.sorted().join("; "))
  }
  let declarations()={
    for (label,value) in (([Acknowledgements],if named{s("acknowledgements")}),([Conflict of Interest Statement],conflict-value),([Authors’ Contributions],if named{s("author-contributions")}),([Funding],fund),([Data Availability Statement],priv("data-availability")),([AI disclosure],priv("ai-declaration"))){
      field(label,value)
    }
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent").any(k=>has(priv(k)))){
      heading(numbering:none,labels.at(i))
      if i==1{method-extra()}
      s(keys.at(i))
      parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{method-extra()}
        s(keys.at(i))
        parbreak()
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
    s("conclusion")
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[here — see Tables after References.]}else{[here — see Figure captions and the separate figure file.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        counter("local-table-note").update(0)
        context {
          {show footnote:f=>{
            counter("local-table-note").step()
            context {
              let mark=numbering("a",counter("local-table-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
        alt-line(meaningful-alt(p.body,p.title))
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){
        heading(numbering:none)[Appendix A]
        counter(heading).update(1)
        part=1
      }
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let graphical()={
    set figure(numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }
  let graphical-legend()=if has(s("graphical-abstract")){
    set figure(numbering:none)
    show figure:f=>context {
      let p=oni-parts(f)
      if p!=none{p.title;parbreak();alt-line(meaningful-alt(p.body,p.title));p.note}
    }
    s("graphical-abstract")
  }
  let figure-legends()={
    field([Graphical abstract legend],graphical-legend())
    field([Additional figure legends],s("figure-legends"))
  }
  let supplement()=field([Supplementary material],s("supplementary"))
  let has-body=("body","introduction","methods","results","discussion","conclusion").any(k=>has(s(k)))
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{strong(meta.title);parbreak();if named{s("cover-letter");field([Authors’ contributions],s("author-contributions"))}}
  else if mode=="graphical"{
    set page(width:18.38cm,height:11.69cm,margin:8mm,numbering:none)
    set text(font:latin-sans,size:12pt)
    align(center+horizon,graphical())
  }
  else if mode=="supplement"{strong(meta.title);parbreak();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");figure-legends()}
  }else{
    title-page()
    if has-body or ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    if mode=="complete"{field([Graphical abstract],graphical())}
    else if has(s("graphical-abstract")){[Graphical abstract is submitted separately. Choose Export file → Graphical abstract to review it; submit the original PowerPoint file.]}
    if has-body{pagebreak(weak:true)}
    capture(combined())
    declarations()
    refs()
    capture(appendices())
    context if query(<art-item>).any(x=>x.value.kind==table){heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("graphical-abstract")) or has(s("figure-legends")){
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Legends to figures]})
      replay(image,legends:mode!="complete")
      figure-legends()
    }
    if mode=="complete"{supplement()}
    else if has(s("supplementary")){[Supplementary material is submitted separately. Choose Export file → Supplementary material.]}
  }
}
