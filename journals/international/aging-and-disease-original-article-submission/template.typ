#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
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
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("figures","tables","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict=priv("competing-interests")
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[Conflict of interest: none declared.]}
  let f=priv("funding")
  let fund=if has(f){f}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    let addresses=g("present_address").split(regex("\s*;\s*")).map(x=>x.split(regex("\s*\|\s*"))).filter(x=>x.len()>1 and x.at(0)!="" and x.at(1)!="")
    let marks=("†","‡","§","¶","‖")
    let mark(n)=marks.at(calc.rem(n,marks.len()))*(calc.floor(n/marks.len())+1)

    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#for (i,x) in addresses.enumerate(){if x.at(0)==a.name{super(mark(i))}}#if a.at("corresponding",default:false){super("*")}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      for (i,x) in addresses.enumerate(){if authors.any(a=>a.name==x.at(0)){[#super(mark(i)) #x.at(0): #x.slice(1).join("|")];parbreak()}else{pair([Present address],x.join(" — "))}}
    }
    pair([Short Title],g("running_head"))
  }
  let abstract-page()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    pair([Key words],meta.keywords_list.join("; "))
  }
  let declarations()={
    field([Funding],fund)
    if named{field([Acknowledgements],s("acknowledgements"))}
    if named{field([Author contributions],s("author-contributions"))}
    field([Data Availability],priv("data-availability"))
    field([Disclosures],conflict-value)
    field([AI disclosure],priv("ai-declaration"))
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Consent],priv("consent"),level:2)
  }
  let sections()={
    let b=s("body")
    let nodes=if has(b){b.at("children",default:(b,))}else{()}
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Materials and Methods],[Materials and methods]))
    if start!=none{for (i,e) in nodes.enumerate(){e;if i==start{method-extra()}}}else{b;method-extra()}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[appears in the tables after the references.]}else{[artwork supplied separately.]}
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
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends {pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        p.body
        if p.note!=none{block(p.note)}
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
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
  let figure-legends()=field([Additional figure legends],s("figure-legends"))
  let supplement()=field([Supplementary material],s("supplementary"))
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title-page();if named{s("cover-letter");field([Suggested reviewers],s("suggested-reviewers"));field([Competing interests],conflict-value)}}
  else if mode=="supplement"{title();appendices();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");figure-legends()}
  }else{
    title-page()
    if ("body","abstract").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    capture(combined())
    declarations()
    pagebreak(weak:true)
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Legends to figures]})
      replay(image,legends:mode!="complete")
      figure-legends()
    }
    if mode=="complete"{appendices();supplement();if named and has(s("cover-letter")){field([Cover letter],s("cover-letter"));field([Suggested reviewers],s("suggested-reviewers"))}}
    else if has(s("supplementary")) or has(s("appendix")){[Supplementary material is supplied separately.]}
  }
}
