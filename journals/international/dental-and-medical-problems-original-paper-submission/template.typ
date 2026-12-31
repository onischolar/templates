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
  // Empty data cells remain as supplied.
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[#label: #value];parbreak()}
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
        if has(a.at("present_address",default:"")){pair([Present address (#a.name)],a.present_address)}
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
      pair([Short title],g("short_title"));pair([Trial registration],g("trial_registration"))
      field([Ethics approval],s("ethics"));field([Consent to participate],s("consent"));field([Data availability],s("data-availability"));field([Consent for publication],s("consent-publication"));field([Use of AI and AI-assisted technologies],s("ai-declaration"))
      field([Suggested reviewers],s("suggested-reviewers"))
    }
  }
  let abstracts()={
    let groups=if g("article_type")=="letter"{(([Introduction],"abstract-background"),([Objectives],"abstract-objective"),([Material and methods],"abstract-methods"),([Results],"abstract-results"),([Discussion],"abstract-discussion"),([Conclusions],"abstract-conclusion"))}else{(([Background],"abstract-background"),([Objectives],"abstract-objective"),([Material and methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"))}
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        pair(label,s(k))
      }
      if g("article_type")!="letter" and has(s("abstract-discussion")){pair([Discussion],s("abstract-discussion"))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let reg()=g(if meta.is_blind{"trial_registration_blind"}else{"trial_registration"})
  let sections()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let entries=(("background",[Introduction]),("methods",[Material and methods]),("results",[Results]),("discussion",[Discussion]),("conclusion",[Conclusions]))
    let key(e)=if e.func()==heading and e.depth==1{let k=lower(number-text(e.body));if k in ("introduction","background"){"background"}else if k.contains("method"){"methods"}else if k in ("results","results and discussion","results & discussion"){"results"}else if k=="discussion"{"discussion"}else if k in ("conclusion","conclusions"){"conclusion"}else{none}}else{none}
    let method-data()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([Statistics],s("statistics"),level:2)
      field([AI in the research],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair([Trial registration],reg())
    }
    let needs(k)=has(s(k)) or (k=="background" and has(s("objective"))) or (k=="methods" and (has(reg()) or has(s("statistics")) or has(s(if meta.is_blind{"ethics-blind"}else{"ethics"})) or has(s(if meta.is_blind{"consent-blind"}else{"consent"})) or has(s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}))))
    let fill(k)={if has(s(k)){s(k);parbreak()};if k=="background"{field([Objectives],s("objective"),level:2)};if k=="methods"{method-data()};if k=="discussion"{field([Limitations of the study],s("limitations"),level:2)}}
    let seen=()
    for e in nodes{
      let k=key(e)
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and needs(j){heading(numbering:none,l);fill(j);seen.push(j)}}}
      e
      if k!=none and k not in seen{fill(k);seen.push(k);if k=="results" and lower(number-text(e.body)) in ("results and discussion","results & discussion"){fill("discussion");seen.push("discussion")}}
    }
    for (j,l) in entries{if j not in seen and needs(j){heading(numbering:none,l);fill(j);seen.push(j)}}
    if "discussion" not in seen and has(s("limitations")){field([Limitations of the study],s("limitations"),level:2)}
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if mode=="complete"{[appears in the display pages.]}else if kind==table{[is supplied separately.]}else{[is supplied separately.]}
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
      set heading(outlined:false,bookmarked:false)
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
    let e=(s(if meta.is_blind{"ethics-blind"}else{"ethics"}),s(if meta.is_blind{"consent-blind"}else{"consent"})).filter(has).join([#parbreak()])
    let ds=(([Trial registration],reg(),"trial"),([Ethics approval and consent to participate],e,"ethics"),([Data availability],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}),"data"),([Consent for publication],s(if meta.is_blind{"consent-publication-blind"}else{"consent-publication"}),"publication"),([Use of AI and AI-assisted technologies],s(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"}),"ai"))
    for (label,val,k) in ds{
      heading(level:2,numbering:none,label)
      if has(val){val}else if meta.at(k+"_not_applicable",default:false){[Not applicable]}else if meta.is_blind{[Withheld for anonymous review.]}else{[Not provided.]}
      parbreak()
    }
  }
  let supplement-note()={
    field([Supplementary material],s("supplement-description"))
    pair([Supplementary DOI],g("supplement_doi"))
  }
  if mode=="metadata"{submission-metadata()}
  else if mode=="abstract"{title();abstracts()}
  else if mode=="references"{refs()}
  else if mode=="graphical-abstract"{set page(numbering:none);show figure:f=>f.body;s("graphical-abstract")}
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
    abstracts()
    field([Highlights],s("highlights"))
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);h(.25em,weak:true);[(#f.body)]}
      capture(sections())
    }
    capture({s("tables");s("figures")},notices:false)
    supplement-note()
    if has(s("appendix")) or has(s("supplementary")){block(width:100%,above:lead,[Supplementary material is separate; study data are deposited in a repository.])}
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){refs()}
    if mode=="complete"{pagebreak(weak:true);replay(table);replay(image)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      heading(numbering:none,[Figure legends])
      replay(image,legend:true)
      s("figure-legends")
    }
    if mode=="complete"{supplement();{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}
    else if has(s("graphical-abstract")){block(width:100%,above:lead,[Graphical abstract (Figure 0) is supplied separately.])}
    if mode!="complete" and named and (has(fund) or has(conflict-value) or has(s("acknowledgements")) or has(s("author-contributions"))){
      block(width:100%,above:lead,[Funding, conflicts of interest, acknowledgments and author contributions are entered in the submission system.])
    }
  }
}
