#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","accepted","cover-letter","manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right,
    header:if has(g("short_title")){context [#upper(g("short_title"))#h(1fr)#counter(page).display("1")]}else{auto})
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  set figure.caption(position:top)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      block(width:100%,below:4pt,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  let body-notes=counter("johp-body-note")
  show footnote:n=>context{
    body-notes.step()
    context{
      let i=body-notes.get().first()
      [#metadata((index:i,body:n.body))<johp-body-note>#super(str(i))]
    }
  }
  let endnotes()=context{
    let items=query(<johp-body-note>).map(v=>v.value)
    if items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for item in items{block(width:100%,[#super(str(item.index)) #item.body])}
    }
  }
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    let notes=counter("johp-table-note")
    notes.update(0)
    {
      show footnote:n=>context{
        notes.step()
        context{
          let mark=numbering("a",notes.get().first())
          [#metadata((owner:owner,mark:mark,body:n.body))<johp-table-note>#super(mark)]
        }
      }
      f
      context{
        for item in query(<johp-table-note>).filter(v=>v.value.owner==owner){
          block(width:100%,above:4pt,text(size:10pt,[#super(item.value.mark) #item.value.body]))
        }
      }
    }
  }
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let sect(t,k)=if available(k){heading(numbering:none,t);flow(s(k))}
  let notice(c)=block(width:100%,above:12pt,below:12pt,text(size:10pt,style:"italic",c))
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let titlepage()={
    v(2em)
    title()
    if named{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let all=people.map(units).flatten().dedup()
      if people.len()>0{
        align(center,people.map(a=>[#a.name#if units(a).len()>0 and all.len()>1{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join(", "))
      }
      for (i,u) in all.enumerate(){block(width:100%,align(center,[#if all.len()>1{super(str(i+1))} #u]))}
      if ("author-note","data-availability","prior-dissemination","acknowledgements","funding","conflicts","author-contributions").any(available) or people.any(a=>has(a.at("email",default:"")) or has(a.at("address",default:"")) or has(a.at("orcid",default:""))){
        heading(numbering:none)[Author Note]
        flow(s("author-note"))
        for a in people{
          if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
        }
        for (lab,k) in (("Data, materials, and code availability","data-availability"),("Prior dissemination","prior-dissemination"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions")){
          if available(k){block([#strong[#lab:] #s(k)])}
        }
        for a in people.filter(a=>a.at("corresponding",default:false) or has(a.at("email",default:""))){
          block([Correspondence: #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}])
        }
      }
    }
  }
  let abs()=if available("abstract") or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none)[Abstract]
    if available("abstract"){
      block(width:100%,{
        set par(first-line-indent:0pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:12pt,[#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")])
    }
  }
  let methods()={
    let body=s("body")
    let bits=if has(body) and body.has("children"){body.children}else{(body,)}
    let first=bits.find(p=>has(p) and p.func()==heading and p.at("depth",default:1)==1)
    let intro=first!=none and first.body in ([Introduction],[INTRODUCTION])
    if not intro {title()}
    show heading.where(level:1):h=>if intro and h.body in ([Introduction],[INTRODUCTION]) {title()} else {h}
    let method=bits.position(p=>has(p) and p.func()==heading and p.at("depth",default:1)==1 and lower(p.body.fields().at("text",default:"")) in ("method","methods","materials and methods"))
    let data=if named and available("data-availability"){s("data-availability")}else{s("anonymous-data-availability")}
    let eth=if named and available("ethics"){s("ethics")}else{s("anonymous-ethics")}
    let extras={
      if has(eth){block([#strong[Ethics and informed consent.] #eth])}
      if available("ai-declaration"){block([#strong[Use of generative AI.] #s("ai-declaration")])}
      if has(data){block([#strong[Data, materials, and code availability.] #data])}
    }
    if method!=none{
      let stop=range(method+1,bits.len()).find(i=>has(bits.at(i)) and bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
      if stop==none{stop=bits.len()}
      flow(bits.slice(0,stop).join())
      if has(extras){parbreak();extras}
      flow(bits.slice(stop).join())
    }else{
      flow(body)
      if has(extras){extras}
    }
  }
  let appendices()=if available("appendix"){
    let x=s("appendix")
    let parts=if x.has("children"){x.children}else{(x,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,strong([Appendix#if count>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(parts.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover-letter"{
    title(t:[Cover Letter])
    title()
    if named{flow(s("cover-letter"));sect("Conflicts of interest","conflicts");sect("Compliance with ethical standards","ethics")}
  }
  else if mode=="supplement"{
    title(t:[Supplementary Material])
    title()
    if available("supplement"){flow(s("supplement"))}else{flow(s("body"));appendices()}
    refs()
    endnotes()
  }
  else if mode=="appendix"{
    title()
    if available("appendix"){appendices()}else{title(t:[Appendix]);flow(s("body"))}
    refs()
    endnotes()
  }
  else{
    if named{titlepage()}
    else{title()}
    abs()
    if available("body") or available("tables") or available("figures"){
      pagebreak(weak:true)
      methods()
      flow(s("tables"))
      flow(s("figures"))
    }
    refs()
    endnotes()
    appendices()
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary Material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover Letter","cover-letter")}
    }else if available("supplement"){notice([Supplementary material is submitted separately. Select Separate supplementary material to export it.])}
  }
}
