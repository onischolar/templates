#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"main")
  let initial=m("submission_stage",d:"initial")=="initial"
  let lead=8.7pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<jacr-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jacr-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"));field([Telephone],m("correspondence_phone"))

  }
  let details()={
    title();signatures();field([Word count],m("word_count"));field([Article type],if m("article_type",d:"original")=="original"{[Original research]}else{[Systematic review]})
    if named{
      part("author-contributions",[Author contributions]);part("leadership-roles",[Leadership roles]);part("social-media-handles",[Social media handles]);part("funding",[Funding and support])
      if has(s("data-responsibility")){part("data-responsibility",[Data statement])}
      else if m("data_statement_confirmed",d:false){heading(numbering:none)[Data statement];[The author(s) declare(s) that they had full access to all of the data in this study and the author(s) take(s) complete responsibility for the integrity of the data and the accuracy of the data analysis.];parbreak()}
    }
  }
  let abstract()={
    let pairs=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}

  }
  let declarations()={
    if has(safe("data-availability")){heading(numbering:none,[Data availability]);safe("data-availability");parbreak()}
    if named{part("acknowledgements",[Acknowledgments])}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the writing process]);safe("ai-disclosure");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jacr-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{if initial or mode=="complete"{[follows at the end of this manuscript.]}else{[supplied separately.]}}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jacr-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jacr-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jacr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jacr-note").update(0)
      {
        show footnote:f=>{counter("jacr-note").step();context{let n=numbering("a",counter("jacr-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jacr-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jacr-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let sections(only:false)={
    let doc=s("body")
    let body=if has(doc){doc.at("children",default:(doc,))}else{()}
    let section-kind(e)=if e.func()==heading and e.depth==1{let k=lower(number-text(e.body));if k in ("limitation","limitations"){"limitations"}else if k in ("take home points","take-home points"){"take-home-points"}else if k in ("conclusion","conclusions"){"conclusions"}}
    let old=range(body.len()).filter(i=>section-kind(body.at(i))!=none)
    let ends=old.map(i=>range(i+1,body.len()).find(j=>body.at(j).func()==heading and body.at(j).depth==1)).map(i=>if i==none{body.len()}else{i})
    let moved=range(body.len()).filter(i=>range(old.len()).any(j=>i >= old.at(j) and i < ends.at(j)))
    let remain=body.enumerate().filter(p=>p.first() not in moved).map(p=>p.last())
    let methods=remain.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none and not only{
      let cut=range(methods+1,remain.len()).find(i=>remain.at(i).func()==heading and remain.at(i).depth==1)
      let cut=if cut==none{remain.len()}else{cut}
      capture(remain.slice(0,cut).join());method-statements();capture(remain.slice(cut).join())
    }else{capture(remain.join(),only:only);if not only{method-statements()}}
    for j in range(old.len()).filter(j=>section-kind(body.at(old.at(j)))=="conclusions"){
      if not only and initial and not has(s("take-home-points")){body.at(old.at(j))}
      else if not only{{show heading: e=>[];body.at(old.at(j))}}
      capture(body.slice(old.at(j)+1,ends.at(j)).join(),only:only)
    }
    for (key,label) in (("limitations",[Limitations]),("take-home-points",[Take Home Points])){
      let match=range(old.len()).filter(j=>section-kind(body.at(old.at(j)))==key)
      if match.len()>0 or has(s(key)){
        if not only{
          if match.len()>0{
            let orig=body.at(old.at(match.first()))
            if key=="take-home-points"{
              show heading.where(level:1):e=>block(sticky:true,above:12pt,below:lead,strong(label))
              orig
            }else{orig}
          }else{heading(numbering:none,label)}
        }
        for j in match{capture(body.slice(old.at(j)+1,ends.at(j)).join(),only:only)}
        if has(s(key)){capture(s(key),only:only)}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true,art-only:true)}
  }else if mode=="summary-sentence"{part("summary-sentence",[Summary Sentence])}
  else if mode=="take-home-points"{part("take-home-points",[Take Home Points])}
  else if mode=="declaration"{if named{part("conflict-of-interest",[Conflict of interest review copy])}else{part("conflict-of-interest-blind",[Conflict of interest review copy])}}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();supplement()}
  else{
    if mode=="complete"{details();pagebreak(weak:true);title()}else{title();signatures()}
    abstract();sections();capture({s("tables");s("figures")},markers:false);appendix();declarations()
    refs()
    context if query(<jacr-art>).any(p=>p.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      replay(image);s("figure-legends");parbreak()
    }
    context if query(<jacr-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    if mode=="complete" or initial{
      context if query(<jacr-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
    }
    if mode=="complete"{
      if supplied{pagebreak(weak:true);supplement()}
      part("summary-sentence",[Summary Sentence]);if named{part("conflict-of-interest",[Conflict of interest review copy]);part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}
    }else{
      if supplied{[Supplementary material is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("review-response"))){[Cover letter and response are supplied separately.];parbreak()};if has(s("summary-sentence")){[Summary Sentence is supplied separately.];parbreak()}
    }
  }
}
