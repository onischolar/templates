#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=14.3pt
  let kind=meta.at("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set par(leading:lead,spacing:0pt)
  set par.line(numbering:if mode in ("main","title-page") and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:10pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+6pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:7.15pt))
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[None.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[No external financial support.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      for a in corresponding{pair([Email],a.at("email",default:""))}
      pair([Postal address],g("correspondence_address"))
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}}
      pair([Word count],g("word_count"))
      pair([Abstract word count],g("abstract_word_count"))
      pair([Number of tables],g("table_count"))
      pair([Number of figures],g("figure_count"))
      pair([Preprint status],g("preprint_status"))
      pair([Preprint link],g("preprint_link"))
      field([Authors’ contributions],s("author-contributions"))
      if has(conflict-value){pair([Declarations of interest],conflict-value)}
      field([Funding],fund)
      field([Acknowledgments],s("acknowledgements"))
    }
  }
  let abstract-page()={
    let rows=(("abstract-objectives",[Objectives]),("abstract-design",[Design]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusion",[Conclusions]))
    let filled=has(s("abstract")) or rows.any(x=>has(s(x.first()))) or has(priv("trial-registration")) or has(priv("review-registration"))
    if filled and (kind not in ("letter","viewpoint") or mode=="complete"){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{if has(s(k)){
        if kind=="brief"{s(k);parbreak()}else{pair(l,s(k))}
      }}
      pair([Trial registration],priv("trial-registration"))
      pair([Review registration],priv("review-registration"))
    }else if filled{[Abstract is not included in this article type.];parbreak()}
    if meta.keywords_list.len()>0 and (kind not in ("letter","viewpoint") or mode=="complete"){pair([Keywords],meta.keywords_list.join("; "))}
    if has(s("abbreviations")){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
  }
  let declarations()={
    field([Practical implications],s("practical-implications"))
    field([Data availability],priv("data-availability"))
    field([Declaration of Generative AI and AI-assisted technologies in the writing process],priv("ai-declaration"))
    if named and mode!="complete"{field([Authors’ contributions],s("author-contributions"))}
    heading(numbering:none,[Acknowledgments])
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    else if not named and has(s("acknowledgements-blind")){s("acknowledgements-blind");parbreak()}
    if has(fund){pair([Funding],fund)}
    if has(conflict-value){pair([Declarations of interest],conflict-value)}
  }
  let main-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let hit=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","method","material and methods"))
    let ethics()={pair([Ethics approval],priv("ethics"));pair([Informed consent],priv("consent"))}
    if hit==none{doc;ethics()}else{
      for (i,e) in nodes.enumerate(){
        e
        if i==hit{ethics()}
      }
    }
  }
  let selected-numbers=g("supplemental_table_numbers").split(regex("[,;\\s]+")).filter(x=>x.match(regex("^[0-9]+$"))!=none).map(int).filter(x=>x > 0).dedup().sorted()
  let combined()={main-body();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((loc:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let original-index(p)=if p.n!=none and number-text(p.n).match(regex("^[0-9]+$"))!=none{int(number-text(p.n))}
  let chosen(p)=p.kind==table and original-index(p) in selected-numbers
  let table-map(p)={
    let n=original-index(p)
    if n==none{return p.n}
    let earlier=selected-numbers.filter(x=>x < n).len()
    if chosen(p){[S#(earlier+1)]}else{str(n - earlier)}
  }
  show ref:r=>context{
    let el=r.element
    let loc=if el!=none and el.func()==figure{el.location()}
    if loc!=none and el.kind==table and el.numbering!=none{
      let n=numbering(el.numbering,..el.counter.at(loc))
      let p=(kind:table,n:n)
      if original-index(p)!=none{link(r.target,[Table #table-map(p)])}else{r}
    }else{r}
  }
  let destination(k)=if k==table{[appears after the references.]}else{[is supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{
        let p=(kind:f.kind,n:n)
        block(width:100%,above:6pt,below:6pt,[#f.supplement #if f.kind==table and p!=none{table-map(p)}else{n} #if p!=none and chosen(p){[appears in the supplementary material.]}else{destination(f.kind)}])
      }
    }
    show table:t=>pdf.artifact([
      #metadata((loc:none,kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[Unnumbered table #destination(table)])}
    ])
    if source-only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()) and not query(<jsams-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-with-notes(body,note:none,key:"")={
    counter("jsams-table-foot").update(0)
    {
      show footnote:f=>{counter("jsams-table-foot").step();context{let n=counter("jsams-table-foot").get().first();[#super(str(n))#metadata((loc:f.location(),key:key,mark:n,body:f.body))<jsams-table-note>]}}
      body
    }
    if note!=none{block(note)}
    context for e in query(<jsams-table-note>).filter(m=>m.value.key==key){block(width:100%,[#super(str(e.value.mark)) #e.value.body])}
  }
  let replay(kind,legends:false,table-set:"main")=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind and (kind!=table or chosen(x)==(table-set=="supplement"))).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #if kind==table{table-map(p)}else{p.n}.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,note:p.note,key:table-set+str(i))
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let appendix()=if has(s("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      context block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first())#if lower(number-text(h.body))!="appendix"{[. #h.body]}]))
    }
    let apnum(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>[(#apnum(n))])
    let ap=s("appendix")
    if not ap.at("children",default:(ap,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])}
    ap
  }
  let cover()=if named{
    title();pair([Article category],(research:[Original research],review:[Review article],brief:[Brief report / research letter / case report],letter:[Letter to the editor],viewpoint:[Viewpoint],consensus:[Consensus statement / guideline],registered:[Registered report]).at(kind))
    pair([Sub-discipline],g("subdiscipline"))
    field([Cover letter],s("cover-letter"))
    field([Funding],fund)
    if has(conflict-value){pair([Declarations of interest],conflict-value)}
    pair([Ethics approval],s("ethics"))
    pair([Preprint status],g("preprint_status"));pair([Preprint link],g("preprint_link"))
  }
  let supplement()={
    context if query(<art-item>).map(m=>m.value).any(chosen){heading(numbering:none,[Supplementary tables]);replay(table,table-set:"supplement")}
    context counter(figure.where(kind:table)).update(query(<art-item>).map(m=>m.value).filter(chosen).len())
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{cover()}
  else if mode=="response-letter"{title();field([Response to reviewers],s("response-letter"))}
  else if mode=="conflict"{title();if named{field([Declaration of interest],conflict-value);s("interest-details")}}
  else if mode=="supplement"{title();capture(combined(),source-only:true);supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true);capture(appendix(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");if mode=="legends"{s("figure-legends")}}
  }else{
    if mode=="complete"{title-page();pagebreak(weak:true)}else{
      counter(page).update(2);title()
      if named and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    }
    abstract-page()
    capture(combined())
    declarations()
    refs()
    capture(appendix())
    context if query(<art-item>).any(x=>x.value.kind==table and not chosen(x.value)){pagebreak(weak:true);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,legends:true);s("figure-legends")
    }
    if mode=="complete"{
      context if query(<art-item>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image)}
      if has(s("supplementary")) or selected-numbers.len()>0{pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
      if named and has(s("interest-details")){field([Declaration of interest details],s("interest-details"))}
      if has(s("response-letter")){field([Response to reviewers],s("response-letter"))}
    }else if has(s("supplementary")) or selected-numbers.len()>0{[Supplementary material is supplied separately.]}
  }
}
