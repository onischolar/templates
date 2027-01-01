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
  let wide=g("review_layout",d:"letter-1.5")=="letter-1.5"
  let line-leading=if wide{8.7pt}else{15.6pt}
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:if wide{"us-letter"}else{"a4"},margin:if wide{70.85pt}else{72pt},numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if wide{21pt}else{36pt},all:false),leading:line-leading,spacing:line-leading,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:line-leading,below:line-leading,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:line-leading,spacing:line-leading)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.caption:c=>if c.kind in (table,image){block(width:100%,sticky:true,align(left,{if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()};emph(c.body)}))}else{c}
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:line-leading,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:line-leading,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let identity(bio:true)={
    if not named{return}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#text(size:12pt,a.name)#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join(linebreak())))
      for (i,u) in all.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{if has(a.at("email",default:"")){block(width:100%,align(center,[Correspondence: #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.name — #a.orcid]))};if has(a.at("address",default:"")){block(width:100%,align(center,[#a.name: #a.address]))};if has(a.at("phone",default:"")){block(width:100%,align(center,[#a.name — Telephone: #a.phone]))}}
    }
    if bio{sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[Notes on contributors];s("author-bios");parbreak()}
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let front()={
    title-block();identity();contributors()
  }
  let declarations()={

    
    let key=if named{"conflicts"}else{"conflicts-blind"}
    sect("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"});sect("Preregistration",if named{"preregistration"}else{"preregistration-blind"});if available(key){sect("Disclosure statement",key)}
    for (label,k) in (("Ethics","ethics"),("Data availability statement","data-availability")){sect(label,if named{k}else{k+"-blind"})}
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    if not available(key){return oni-run-in-headings(b,levels:(4,5))}
    let raw=b
    let bits=if has(raw){raw.at("children",default:(raw,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{oni-run-in-headings(b,levels:(4,5));heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{oni-run-in-headings(bits.slice(0,stop).join(),levels:(4,5));heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();oni-run-in-headings(bits.slice(stop).join(),levels:(4,5))}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:line-leading,entry-spacing:0pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:18pt,below:8pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let table-body(body)=context{
    let owner=here()
    let c=counter("jttm-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jttm-note>#super(mark)]}}
      body
    }
    context for e in query(<jttm-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<jttm-note>).any(m=>m.value.loc==e.note.location()){e}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<jttm-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#text("Insert ")#f.supplement #n#text(" about here")]))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jttm-art>]);if not source-only{block(align(center,[#text("Insert Table about here")]))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={body-with-ai();s("tables");s("figures")}
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)={let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup();if values.len()>0{block(width:100%,above:4pt,[*Alt text:* #values.join("; ")])}}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<jttm-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if (i==0 and mode not in ("figures","tables","captions")) or i>0{pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n]#linebreak()#if r.title!=none{emph(r.title)}])}
      if kind==table{table-body(cap);table-body(r.body)}
      else if captions{cap;alt-line(r.body,r.title)}
      else if artwork{cap;alt-line(r.body,r.title);oni-figure(r.body,kind:image,caption:none)}
      if kind==table or captions or artwork{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        r.footnotes
      }
    }
    
  }
  let source()={display-content();appendix()}
  if mode=="title"{front();if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding")};declarations();sect("AI declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="supplement"{
    title-block();block([Journal of Travel & Tourism Marketing — Supplementary material]);identity(bio:false)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement");refs()
  }
  else if mode in ("figures","tables","captions"){
    capture(source(),source-only:true)
    deferred(if mode=="tables"{table}else{image},artwork:mode!="captions",captions:mode=="captions")
  }else{
    if named{front();sect("Acknowledgements","acknowledgements");sect("Funding","funding");declarations();sect("AI declaration","ai-declaration");pagebreak(weak:true)}
    title-block()
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("article_type")){block([Paper type: #g("article_type")])};word-count()
    if available("abstract"){pagebreak(weak:true)}
    if wide{capture(display-content())}else{show figure.where(kind:image):f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})};display-content()}
    if not named{declarations();sect("AI declaration","ai-declaration-blind")}
    refs()
    if wide{capture(appendix());deferred(image,artwork:true);deferred(table)}else{show figure.where(kind:image):f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})};appendix()}
    if mode=="complete"{sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      
      
    }
  }
}
