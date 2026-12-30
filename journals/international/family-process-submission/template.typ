#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named= not meta.is_blind and mode in ("title","complete","manuscript","inline","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:10pt)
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
  let note-symbol(i)=numbering("a",i)
  show footnote.entry:e=>context{
    if mode not in ("figures","tables") and not query(<ajcp-table-note>).any(x=>x.value.origin==e.note.location()){e}
  }
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    let nc=counter("ajcp-table-note")
    nc.update(0)
    {
      show footnote:n=>context{
        nc.step()
        context{
          let i=nc.get().first()
          [#metadata((owner:owner,index:i,body:n.body,origin:n.location()))<ajcp-table-note>#super(note-symbol(i))]
        }
      }
      f
      context{
        let entries=query(<ajcp-table-note>).map(x=>x.value).filter(x=>x.owner==owner)
        for n in entries{block(width:100%,above:4pt,[#super(note-symbol(n.index)) #n.body])}
        if entries.len()>0 and mode not in ("manuscript","figures","tables"){counter(footnote).update(n=>calc.max(0,n - entries.len()))}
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
  let abs()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let titlepage()={
    title()
    if named{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for a in people{
        block(width:100%,sticky:true,strong(a.name))
        if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        for (lab,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
          if has(v){block([#lab: #v])}
        }
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
    }
    if named{
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      if ("acknowledgements","funding").any(available){
        heading(numbering:none)[Acknowledgments]
        if available("acknowledgements"){s("acknowledgements");parbreak()}
        if available("funding"){block([#strong[Funding:] #s("funding")])}
      }
      for (lab,k) in (("Author note","author-note"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("CRediT author contributions","author-contributions"),("Present address details","present-address")){
        sect(lab,k)
      }
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f,marker:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes,supplement:f.supplement))<ajcp-display>])
    if marker{block([#f.supplement #numbering(f.numbering,fnum(f)) is supplied separately.])}
  }
  let record-table(t,marker:false)={pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none,supplement:[Table]))<ajcp-display>]);if marker{block([Uncaptioned table is supplied separately.])}}
  let render-displays(k,legends:false)=context{
    let items=query(<ajcp-display>).map(x=>x.value).filter(x=>x.kind==k)
    if legends and (items.len()>0 or available("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,item) in items.enumerate(){
      if not legends and (mode not in ("figures","tables") or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if k==table and item.title!=none {
        {
          set figure(supplement:[Table],numbering:n=>item.n)
          oni-figure(item.body,kind:table,caption:item.title)
        }
        if item.translated!=none{block(item.translated)}
      }else if k==table{
        {
          set figure(numbering:none,alt:"Uncaptioned table")
          oni-figure(item.body,kind:table)
        }
      }else if legends{
        if item.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#item.supplement #item.n] #item.title])}
        if item.translated!=none{block(item.translated)}
      }else{if item.n!=none{block(width:100%,sticky:true,strong([#item.supplement #item.n]))};align(center,item.body)}
      if item.note!=none and (legends or k==table){block(above:6pt,text(size:12pt,item.note))}
      if item.footnotes!=none and (legends or k==table){item.footnotes}
    }
    if legends and available("figure-legends"){s("figure-legends")}
  }
  let strip-body-notes(x)=if has(x){
    if x.has("children"){x.children.filter(y=>y.func()!=footnote).join()}else if x.func()!=footnote{x}
  }
  let deferred-record()={
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show selector(text).or(heading,math.equation,raw,line,quote,footnote,footnote.entry,ref):_=>[]
    show figure.where(kind:image):set figure(alt:"Separate figure")
    show figure.where(kind:table):set figure(alt:"Separate table")
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    show table:t=>record-table(t)
    strip-body-notes(s("body"))
    strip-body-notes(s("figures"))
    strip-body-notes(s("tables"))
  }
  let body-flow()={
    let b=s("body")
    let ai=if named{"ai-disclosure"}else{"ai-disclosure-blind"}
    let ethics=if named{"ethics"}else{"ethics-blind"}
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let i=pieces.position(p=>p.func()==heading and p.at("depth",default:1)==1 and p.body in ([Method],[Methods],[Materials and Methods],[Materials and methods],[Research Methods],[Methodology],[METHODS]))
    if not available(ai) and not available(ethics){flow(b)}else{
      if i==none{flow(b)}
      else{flow(pieces.slice(0,i+1).join())}
      for (lab,k) in (("Ethics approval",ethics),("AI use disclosure",ai)){
        if available(k){heading(level:if i==none{1}else{2},numbering:none,lab);s(k);parbreak()}
      }
      if i!=none{flow(pieces.slice(i+1).join())}
    }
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
  let supplementary()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    flow(s("supplement"))
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{titlepage();if named{sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    if available("supplement"){supplementary()}
    if available("appendix"){appendix()}
    if not available("supplement") and not available("appendix"){flow(s("body"))}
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
    if named and (people.len()>0 or has(g("trial_registration")) or ("author-note","conflicts","data-availability","acknowledgements","funding","ethics","consent-participate","consent-publication","permissions","author-contributions","ai-disclosure").any(available)){
      titlepage()
      pagebreak(weak:true)
    }
    title()
    if not named{sect("Conflict of interest","conflicts-blind")}
    abs()
    if mode=="manuscript"{
      {
        show figure.where(kind:image):set figure(alt:"Separate figure")
        show figure.where(kind:table):set figure(alt:"Separate table")
        show figure.where(kind:image):f=>record(f,marker:true)
        show figure.where(kind:table):f=>record(f,marker:true)
        show table:t=>record-table(t,marker:true)
        body-flow()
        s("tables")
        s("figures")
      }
      refs()
      render-displays(image,legends:true)
      context{
        if query(<ajcp-display>).any(x=>x.value.kind==table){notice([Tables are supplied in a separate artwork file.])}
        if query(<ajcp-display>).any(x=>x.value.kind==image){
          notice([Figure artwork is supplied separately.])
        }
      }
    }else{
      if mode=="inline"{
        show figure.where(kind:image):f=>{record(f);f}
        body-flow();s("tables");s("figures")
      }else{body-flow();s("tables");s("figures")}
      refs()
      if mode=="inline"{render-displays(image,legends:true)}
    }
    if mode=="complete"{sect("Figure legends","figure-legends")}
    if not named{for (lab,k) in (("Data availability","data-availability-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Funding","funding-blind")){sect(lab,k)}}
    if mode=="complete"{
      appendix()
      if available("supplement"){pagebreak(weak:true);heading(numbering:none)[Supporting information];supplementary()}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("appendix"){notice([Appendices are supplied as a separate supporting file.])}
      if available("supplement"){notice([Supporting information is not included in this manuscript.])}
    }
  }
}
