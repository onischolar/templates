#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover")
  let authors=if named{meta.authors}else{()}
  let orgs=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:15.6pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(size:12pt,weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):f=>context {
    let p=oni-parts(f)
    if p==none{f}else{
      let key=f.location()
      p.captions
      {
        show footnote:n=>context {
          let mark=str(counter(footnote).at(n.location()).first())
          pdf.artifact([#metadata((key,n.location(),mark,n.body))<table-note>])
          super(mark)
        }
        p.body
      }
      if p.note!=none{p.note}
      p.footnotes
      for note in query(<table-note>).map(m=>m.value).filter(v=>v.first()==key).dedup(){block(width:100%,above:lead,[#note.at(2) #note.at(3)])}
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.at(1)==e.note.location()){e}
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set par(justify:false)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Main text word count],g("word_count"))
      pair([Present address],g("present_address"))
    }
  }
  let abstracts()={
    let conclusion=("abstract-conclusion","abstract-conclusions").map(s).filter(has).join([ ])
    let groups=(([Background],"abstract-background"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(conclusion) or has(s("abstract-objective")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in groups{pair(label,if key=="abstract-conclusion"{conclusion}else if key=="abstract-background"{(s(key),s("abstract-objective")).filter(has).join([ ])}else{s(key)})}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let method-disclosure()={
    field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
    field([Consent for publication],s(if meta.is_blind{"consent-publication-blind"}else{"consent-publication"}),level:2)
    field([AI used in the research],s("ai-methods"),level:2)
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],[Introduction and objective],[Introduction and Objective])),([Methods],"methods",([Methods],[Materials and Methods],[Material and Methods],[Materials and methods],[Patients and Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Limitations],"limitations",([Limitations],)),([Conclusions],"conclusions",([Conclusions],[Conclusion])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      if has(s(groups.at(i).at(1))){heading(groups.at(i).first());s(groups.at(i).at(1));parbreak()}
      if i==1 {method-disclosure()}
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    let method-end=if idx.at(1)!=none{
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for (i,e) in nodes.enumerate() {
      if method-end==i{method-disclosure()}
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))) {method-disclosure()}
    for i in range(2,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let declarations()={
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      if not has(s("funding")) and g("funding_status")=="none"{field([Funding],[No specific funding was received.])}
      field([Author contributions],s("author-contributions"))
      field([Data availability],s("data-availability"))
    }else{field([Data availability],s("data-availability-blind"))}
        let conflict=s(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"})
    if has(conflict){field([Declaration of Interest],conflict)}
    else if g("conflict_status")=="none"{field([Declaration of Interest],[None.])}
    else{heading(numbering:none,[Declaration of Interest])}
    field([Declaration of generative AI and AI-assisted technologies in the writing process],s("ai-disclosure"))
  }
  let paragraphs(c,art:false)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)){out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if not has(c){return ()}
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let art-chunk(i,c)={
    show figure:f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<source-art-position>])}#f]
    c
    parbreak()
  }
  let place-art(c)=context {
    let chunks=("tables","figures").map(s).filter(has).map(v=>paragraphs(v,art:true)).flatten().enumerate().map(((i,c))=>art-chunk(i,c))
    let labels=query(<source-art-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  let supplementary(appendix-only:false)={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1) {heading[ #[Appendix]]}
      for e in nodes {
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 {
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(part,1)
          set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="references"{refs()}
  else if mode=="cover"{title-page();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title();supplementary();refs()}
  else if mode=="graphical-abstract"{title();{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
  else {
    if named{title-page();parbreak()}else{title()}
    abstracts()
    set heading(numbering:"1.1")
    place-art(narrative())
    field([Figure legends],s("figure-legends"))
    declarations()
    refs()
    if has(s("appendix")){pagebreak(weak:true);supplementary(appendix-only:mode!="complete")}
    else if mode=="complete"{supplementary()}
    if mode!="complete" and (has(s("supplementary")) or has(s("supplementary-references"))){block(width:100%,above:6pt,below:6pt,[Supplementary material is supplied separately. Choose Supplementary material.])}
    if has(s("graphical-abstract")){if mode=="complete"{pagebreak(weak:true);{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}else{block([The graphical abstract is submitted separately. Choose Graphical abstract.])}}
    if named and has(s("cover-letter")){if mode=="complete"{field([Cover letter],s("cover-letter"))}else{block([The cover letter is supplied separately.])}}
  }
}
