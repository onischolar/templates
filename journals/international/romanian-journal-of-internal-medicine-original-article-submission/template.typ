#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,strong(value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No funding was received.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let support()=if named{
    field([Financial disclosure],fund)
    field([Conflict of interest],conflict-value)
    field([Acknowledgments],s("acknowledgements"))
  }
  let title-page()={
    title()
    pair([Word count],g("word_count"))
    
    if named {
      for a in authors {
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Address],g("correspondence_address"))
      pair([Present addresses],g("present_addresses"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
      field([Conference presentation],s("presentation"))
      field([Grant support],fund)
      field([Conflict of interest],conflict-value)
      field([Acknowledgments],s("acknowledgements"))
    }
    pair([Running head],g("short_title"))
    
  }
  let abstracts()={
    let groups=(([Introduction],"abstract-objective"),([Materials and Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        if has(s(k)) or (k=="abstract-objective" and has(s("abstract-background"))){
          pair(label,[#s(k) #if k=="abstract-objective"{s("abstract-background")}])
        }
      }
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair([Conclusion],s("abstract-conclusions"))}
    }
    if has(s("what-is-new")){block(width:100%,stroke:.5pt,inset:9pt,above:lead,below:lead,[*What is new/what is important?*\ #s("what-is-new")])}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    if has(s("abstract-translated")){set text(lang:"ro");field([Rezumat],s("abstract-translated"));pair([Cuvinte-cheie],g("translated_keywords"))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],)),([Materials and Methods],"methods",([Materials and Methods],[Material and Methods],[Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Study Limitations],"limitations",([Study Limitations],[Limitations])),([Conclusion],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}))
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}))
      field([Statistics],s("statistics"))
      field([AI in the research],s("ai-methods"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{[is placed after the references.]}else{[is supplied separately. Select Separate figures.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#if f.kind==image {[(place for figure #n)]}else{[#f.supplement #n #destination(f.kind)]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.at(1)==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or mode not in ("tables","figures","legends")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{
        cap
        {
          set footnote(numbering:"a")
          counter(footnote).update(0)
          show footnote:f=>context{
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata((i,f.location(),numbering("a",n),f.body))<table-note>])
            super(numbering("a",n))
          }
          p.body
        }
      }
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
      if kind==table{for note in query(<table-note>).map(m=>m.value).filter(v=>v.first()==i).dedup(){block(width:100%,above:lead,[#super(note.at(2)) #note.at(3)])}}
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #[Appendix] #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#[Appendix]]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([Supplementary material],s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{
    title(value:[Cover letter])
    title()
    if named{
      field([Cover letter],s("cover-letter"))
      support()
      field([Statistical review],s("statistical-review"))
    }
  }
  else if mode=="contributors"{
    title(value:[Contributors' statement])
    title()
    if named{field([Author contributions],s("author-contributions"))}
  }
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field([Figure legends],s("figure-legends"))}
  }
  else{
    if named and mode in ("complete","main"){title-page();pagebreak(weak:true)}
    title()
    if named and mode not in ("complete","main"){
      for a in authors{a.name;parbreak()}
      for u in orgs{u;parbreak()}
    }
    abstracts()
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);h(.25em,weak:true);[(#f.body)]}
      capture(sections())
    }
    capture({s("tables");s("figures")},notices:false)
    field([Data availability],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    if named{support()}else if has(conflict-value){field([Conflict of Interest Statement],conflict-value)}
    field([Declaration Regarding the Use of AI and AI-Assisted Technologies],s("ai-declaration"))
    refs()
    replay(table)
    if mode=="complete"{replay(image)}else{pagebreak(weak:true);replay(image,legend:true)}
    field([Figure legends],s("figure-legends"))
    if mode=="complete"{supplement()}
    else{supplement(appendix-only:true)}
    if mode!="complete" and has(s("supplementary")){block(width:100%,above:lead,[#[Supplementary material is provided separately. Choose Supplementary material.]])}
    if named and mode=="complete"{field([Author contributions],s("author-contributions"));field([Cover letter],s("cover-letter"));field([Statistical review],s("statistical-review"))}
  }
}
