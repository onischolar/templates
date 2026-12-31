#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"complete")
  let named= not meta.is_blind and mode in ("title","complete","manuscript","revision")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:10pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let note-symbol(i)=("†","‡","§","¶").at(calc.rem(i - 1,4)) * (1 + int(calc.floor((i - 1)/4)))
  show footnote.entry:e=>context{
    if mode not in ("figures","tables") and not query(<bjdp-table-note>).any(x=>x.value.origin==e.note.location()){e}
  }
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    let nc=counter("bjdp-table-note")
    nc.update(0)
    {
      show footnote:n=>context{
        nc.step()
        context{
          let i=nc.get().first()
          [#metadata((owner:owner,index:i,body:n.body,origin:n.location()))<bjdp-table-note>#super(note-symbol(i))]
        }
      }
      f
      context{
        let entries=query(<bjdp-table-note>).map(x=>x.value).filter(x=>x.owner==owner)
        for n in entries{block(width:100%,above:4pt,[#super(note-symbol(n.index)) #n.body])}
        if entries.len()>0 and mode not in ("revision","figures","tables"){counter(footnote).update(n=>calc.max(0,n - entries.len()))}
      }
    }
  }
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:9pt,below:9pt,text(size:10pt,style:"italic",c))
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }else{s("bib_manual")}
  }
  let abs(main:false)={
    let groups=(("Objectives","abstract-objectives"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    let research=g("article_type",d:"research")!="review"
    if research{groups.insert(1,("Design","abstract-design"))}
    if available("abstract") or groups.any(x=>available(x.last())) or available("abstract-design") or has(g("trial_registration")){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (label,k) in groups{
        let vals=if not research and k=="abstract-methods"{("abstract-design","abstract-methods").filter(available).map(s)}else if available(k){(s(k),)}else{()}
        if vals.len()>0{block([#strong(label): #vals.join([ ])])}
      }
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    }
    if main and (available("practitioner-points") or available("body")){
      heading(numbering:none)[Practitioner Points]
      let x=s("practitioner-points")
      if has(x){
        let contains-list(v)={
          if v==none{return false}
          if v.func() in (list,list.item){return true}
          v.at("children",default:()).any(contains-list) or (v.has("body") and contains-list(v.body))
        }
        if contains-list(x){flow(x)}else{list(x)}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if main and has(g("preregistration")){block([Preregistration: #g("preregistration")])}
  }
  let titlepage()={
    title()
    if named{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if has(g("short_title")){block([Running title: #g("short_title")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      for a in people{
        block(width:100%,sticky:true,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        for (lab,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
          if has(v){block([#lab: #v])}
        }
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
    }
    abs()
    if named{
      for (lab,k) in (("Author note","author-note"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Author contributions","author-contributions"),("AI use disclosure","ai-disclosure")){
        sect(lab,k)
      }
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},supplement:f.supplement,alt:f.at("alt",default:none)))<bjdp-display>])
  }
  let record-table(t)={pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,supplement:[Table],alt:none))<bjdp-display>])}
  let render-displays(k,legends:false)=context{
    let items=query(<bjdp-display>).map(x=>x.value).filter(x=>x.kind==k)
    if legends and items.len()>0{pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,item) in items.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if k==table{
        set figure(supplement:[Table],numbering:if item.n==none{none}else{n=>item.n})
        oni-figure(item.body,kind:table,caption:item.title)
      }else if legends{
        if item.title!=none{block(width:100%,below:6pt,sticky:true,[#if item.n!=none{strong([#item.supplement #item.n. ])} #item.title])}
      }else{
        figure(item.body,kind:image,supplement:item.supplement,numbering:if item.n==none{none}else{n=>item.n},caption:item.title,alt:item.alt)
      }
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(above:6pt,text(size:10pt,item.note))}
    }
  }
  let strip-body-notes(x)=if has(x){
    if x.has("children"){x.children.filter(y=>y.func()!=footnote).join()}else if x.func()!=footnote{x}
  }
  let deferred-record()={
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show text:_=>[]
    show heading:_=>[]
    show math.equation:_=>[]
    show raw:_=>[]
    show line:_=>[]
    show quote:_=>[]
    show footnote:_=>[]
    show footnote.entry:_=>[]
    show ref:_=>[]
    show figure.where(kind:image):set figure(alt:"Separate figure")
    show figure.where(kind:table):set figure(alt:"Separate table")
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    show table:t=>record-table(t)
    strip-body-notes(s("body"))
    strip-body-notes(s("figures"))
    strip-body-notes(s("tables"))
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0 or mode=="complete" or (mode=="supplement" and available("body")){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:12pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    if available("supplement"){flow(s("supplement"))}else{flow(s("body"));appendix()}
    refs()
  }
  else if mode=="appendix"{
    title()
    if available("appendix"){appendix()}else{title(t:[Appendix]);flow(s("body"))}
    refs()
  }
  else if mode in ("figures","tables"){
    deferred-record()
    render-displays(if mode=="tables"{table}else{image})
  }
  else{
    if named and (people.len()>0 or has(g("short_title")) or ("author-note","conflicts","data-availability","acknowledgements","funding","ethics","consent-participate","consent-publication","permissions","author-contributions","ai-disclosure").any(available)){
      titlepage()
      pagebreak(weak:true)
    }
    title()
    abs(main:true)
    if mode=="revision"{
      {
        show figure.where(kind:image):set figure(alt:"Separate figure")
        show figure.where(kind:table):set figure(alt:"Separate table")
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        show table:t=>record-table(t)
        flow(s("body"))
        s("tables")
        s("figures")
      }
      refs()
      render-displays(image,legends:true)

    }else{
      flow(s("body"))
      s("tables")
      s("figures")
      refs()
    }
    sect("Figure legends","figure-legends")
    if not named{for (lab,k) in (("Ethics approval","ethics-blind"),("Data availability","data-availability-blind"),("Conflict of interest","conflicts-blind"),("AI disclosure","ai-disclosure-blind")){sect(lab,k)}}
    if mode=="complete"{
      appendix()
      if available("supplement"){pagebreak(weak:true);sect("Supporting information","supplement")}
    }else{
      appendix()
    }
  }
}