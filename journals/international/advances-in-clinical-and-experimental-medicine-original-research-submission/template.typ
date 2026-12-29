#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and r.element.kind=="oni-subfigure"{
      show regex("\\([a-z]\\)"):t=>upper(t.text)
      r
    }else{r}
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set block(above:lead,below:lead)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show table.cell:c=>if c.body in ([],[ ]){[–]}else{c}
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,strong(value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No funding was received.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let submission-metadata()={
    title(value:[Submission metadata])
    title()
    if named {
      for a in authors {
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        parbreak()
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
      field([Financial disclosure],fund)
      field([Conflict of interest],conflict-value)
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
      field([Preprint disclosure],s("preprint-disclosure"))
      field([Suggested reviewers],s("suggested-reviewers"))
    }
  }
  let abstracts()={
    let groups=(([Background],"abstract-background"),([Objectives],"abstract-objective"),([Materials and methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        pair(label,s(k))
      }
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair([Conclusions],s("abstract-conclusions"))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([Background],"background",([Background],[Introduction])),([Materials and methods],"methods",([Materials and methods],[Materials and Methods],[Material and Methods],[Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Limitations of the study],"limitations",([Limitations of the study],[Study Limitations],[Limitations])),([Conclusions],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([Statistics],s("statistics"),level:2)
      field([AI in the research],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair([Trial registration],g("trial_registration"))
    }
    let special-index=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Objectives],[Objective]))
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if i==1 and idx.at(1)==none and special-index==none{field([Objectives],s("objective"))}
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      if idx.at(1)==i and special-index==none{field([Objectives],s("objective"))}
      e
      if special-index==i{s("objective");parbreak()}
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
  let destination(kind)=if mode=="complete"{[is included in the separate display pages.]}else if kind==table{[is supplied separately. Select Separate tables.]}else{[is supplied separately. Select Separate figures.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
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
  show footnote.entry:e=>context if not query(<inline-note>).any(x=>x.value==e.note.location()) and not query(<table-note>).any(x=>x.value.at(1)==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or mode not in ("tables","figures","legends")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{
        cap
        {
          counter(footnote).update(0)
          show footnote:f=>context{
            let n=counter(footnote).at(f.location()).first()
            let mark=numbering("a",n)
            pdf.artifact([#metadata((i,f.location(),mark,f.body))<table-note>])
            super(mark)
          }
          p.body
        }
        for n in query(<table-note>).map(x=>x.value).filter(x=>x.first()==i).dedup(){block(width:100%,above:lead,[#super(n.at(2)) #n.at(3)])}
      }
      else{
        if not legend{
          show regex("\\([a-z]\\)"):t=>upper(t.text)
          align(center,p.body)
        }
        cap
      }
      if p.translated!=none{block(p.translated)}
      if not legend or mode in ("main","legends"){if p.note!=none{block(p.note)};p.footnotes}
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
          show figure.where(kind:table):set figure(numbering:n=>numbering("A1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([Supplementary material],s("supplementary"))}
  }
  let declarations()={
    heading(numbering:none,[Declarations])
    for (label,key) in (([Data availability],"data-availability"),([Consent for publication of personal information],"consent-publication"),([Use of AI and AI-assisted technology],"ai-declaration")){
      let val=s(if meta.is_blind{key+"-blind"}else{key})
      field(label,if has(val){val}else{[Not applicable] },level:2)
    }
  }
  let supplement-note()={
    field([Supplementary material],s("supplement-description"))
    pair([Supplementary DOI],g("supplement_doi"))
  }
  if mode=="metadata"{submission-metadata()}
  else if mode=="abstract"{title();abstracts()}
  else if mode=="references"{refs()}
  else if mode=="graphical-abstract"{if has(s("graphical-abstract")){{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}else{title()}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field([Figure legends],s("figure-legends"))}
  }
  else{
    if mode=="complete" and named{submission-metadata();pagebreak(weak:true)}
    title()
    if named and mode=="main"{for a in authors{a.name;parbreak()};for u in orgs{u;parbreak()}}
    if mode=="complete"{abstracts()}
    else if ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))) or meta.keywords_list.len()>0{
      block(width:100%,above:lead,[The abstract and keywords are supplied in the Abstract component for the submission system.])
    }
    field([Highlights],s("highlights"))
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);h(.25em,weak:true);[(#f.body)]}
      capture(sections())
    }
    capture({s("tables");s("figures")},notices:false)
    supplement-note()
    if has(s("appendix")) or has(s("supplementary")){
      block(width:100%,above:lead,[Supplementary files are supplied separately. Choose Supplementary material.])
    }
    declarations()
    if mode=="complete"{pagebreak(weak:true);refs();replay(table);replay(image)}
    else{
      if has(s("bibliography")) or has(s("bib_manual")){block(width:100%,above:lead,[The bibliography is supplied as a separate file. Choose References.])}
      if has(s("tables")){block(width:100%,above:lead,[Tables are supplied separately. Choose Separate tables.])}
      if has(s("figures")){block(width:100%,above:lead,[Figures are supplied separately. Choose Separate figures.])}
    }
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      heading(numbering:none,[Figure legends])
      replay(image,legend:true)
      s("figure-legends")
    }
    if mode=="complete"{supplement();{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}
    else if has(s("graphical-abstract")){block(width:100%,above:lead,[The graphical abstract is supplied separately. Choose Graphical abstract.])}
    if mode!="complete" and named and (has(fund) or has(conflict-value) or has(s("acknowledgements")) or has(s("author-contributions"))){
      block(width:100%,above:lead,[Funding, conflicts of interest, acknowledgments and author contributions are entered in the submission system. Choose Submission metadata.])
    }
  }
}
