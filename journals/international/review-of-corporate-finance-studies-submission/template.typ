#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let accepted=mode=="accepted"
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:if named and mode!="reply"{authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set text(size:11pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let alts(c)={
    if c.func()==image{
      let a=c.at("alt",default:"")
      if a in (none,""){()}else{(a,)}
    }else{
      let ch=c.at("children",default:())
      if c.has("body"){ch.push(c.body)}
      ch.map(alts).flatten()
    }
  }
  let valid-alt(a,t)=a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!="" and a.replace(regex("[[:space:]]+")," ")!=number-text(t).replace(regex("[[:space:]]+")," ")
  show:oni-figures.with(layout:p=>{
    if p.above{p.words;p.captions;v(4pt,weak:true);p.body}else{p.body;p.words;p.captions}
    if p.kind==image{
      let descriptions=alts(p.body).filter(a=>valid-alt(a,p.title)).dedup()
      block(width:100%,above:4pt,text(size:11pt)[Alt text: #if descriptions.len()>0{descriptions.join("; ")}else{[Supply a concise description of this figure, distinct from its caption.]}])
    }
    if p.note!=none{block(width:100%,above:4pt,text(size:11pt,p.note))}
    p.footnotes
  })
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(t)))}
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity(private:true)={
    if not named{return}
    let chosen=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,above:8pt,sticky:true,strong(a.name))
      for (label,value) in (("Affiliation",aff(a)),("E-mail",a.at("email",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){
        if has(value){block([#label: #value])}
      }
      if a in chosen or (chosen.len()==0 and a==fallback){block([Corresponding author])}
    }
    if private{sect("Author note","author-note");sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Competing interests","conflicts")}
  }
  let abstract()=if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  let main-body()={
    let b=s("body")
    if not has(b){return}
    let bits=b.at("children",default:(b,))
    let idx=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Introduction],[INTRODUCTION]))
    if idx==none{oni-run-in-headings(b,levels:(4,5))}
    else{
      let stop=range(idx+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
      bits.slice(0,idx).join()
      {set heading(numbering:none);oni-run-in-headings(bits.slice(idx,if stop==none{bits.len()}else{stop}).join(),levels:(4,5))}
      counter(heading).update(0)
      if stop!=none{oni-run-in-headings(bits.slice(stop).join(),levels:(4,5))}
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix(label,key,prefix)=if available(key){
    heading(numbering:none,label)
    {
      set heading(supplement:label,numbering:if key=="appendix"{"A.1"}else{(..nums)=>"IA."+nums.pos().map(str).join(".")})
      set figure(numbering:n=>prefix+str(n))
      set math.equation(numbering:n=>"("+prefix+str(n)+")")
      for c in (heading,figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      s(key)
    }
  }
  let capture(body,group:"main")={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
      pdf.artifact([#metadata((group:group,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<rcfs-table>])
      if n!=none{block(width:100%,above:6pt,below:6pt,[Table #n appears on a separate page.])}
    }
    show table:t=>{pdf.artifact([#metadata((group:group,n:none,body:t,title:none,translated:none,note:none,footnotes:[]))<rcfs-table>])}
    body
  }
  let deferred(group)=context{
    for r in query(<rcfs-table>).map(m=>m.value).filter(r=>r.group==group){
      pagebreak(weak:true)
      if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[Table #r.n] #if r.title!=none{r.title}])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
  }
  if mode=="reply"{
    title-block(t:[Reply to referee #g("referee_number")])
    title-block()
    if available("referee-reply"){s("referee-reply")}else if available("body"){main-body();refs()}
  }else if mode=="internet"{
    title-block()
    if named{identity(private:false)}
    appendix([Internet Appendix],"internet-appendix","IA.")
  }else if mode=="title"{title-block();identity()}
  else{
    title-block()
    identity()
    abstract()
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if available("body"){pagebreak(weak:true)}
    let main-content()={main-body();sect("Tables","tables");sect("Figures","figures");appendix([Appendix],"appendix","A.")}
    if accepted{capture(main-content())}else{main-content()}
    if accepted and available("internet-appendix"){[The Internet Appendix is supplied as a separate file. Select Separate Internet Appendix under Export file.]}
    let code-key=if named{"code-availability"}else{"code-availability-blind"}
    if accepted or available(code-key){heading(numbering:none)[Code Availability];s(code-key);parbreak()}
    refs()
    if accepted{deferred("main")}
    if not accepted and available("internet-appendix"){pagebreak(weak:true);appendix([Internet Appendix],"internet-appendix","IA.")}
    if mode=="complete" and available("referee-reply"){pagebreak(weak:true);sect("Reply to referee "+g("referee_number"),"referee-reply")}
  }
}
