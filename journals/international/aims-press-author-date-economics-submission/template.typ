#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let target=g("target_journal",d:"qfe")
  let qfe=target in ("qfe","gf")
  let journal=(qfe:"Quantitative Finance and Economics",nar:"National Accounting Review",gf:"Green Finance",dsfe:"Data Science in Finance and Economics").at(target)
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let marks(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let correspond=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  if correspond.len()==0 and fallback!=none{correspond=(fallback,)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:19mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:4pt,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1.",..n)}else{none})
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:15pt,below:6pt)
  show heading.where(level:1):set block(above:15pt,below:15pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  let table-body(body)=context{
    let owner=here()
    let c=counter("aims-ad-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{
          let mark=numbering("a",c.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<aims-ad-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<aims-ad-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<aims-ad-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show:oni-figures.with(layout:p=>{
    let captions={
      p.words
      if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}
      else{p.captions}
    }
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  show regex("[!-~]{60,}"):r=>r.text.clusters().chunks(10).map(t=>t.join("")).join(sym.zws)
  let statement(k,label,required:false)=if required or has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let main-body()={
    let method=s("methods")
    let ethics=s(if named{"ethics"}else{"ethics-blind"})
    let body=s("body")
    let add()={
      if has(method){method;parbreak()}
      if has(ethics){heading(level:2,numbering:none)[Ethics approval and consent];ethics;parbreak()}
    }
    if not has(method) and not has(ethics){body}
    else{
      let nodes=if has(body){body.at("children",default:(body,))}else{()}
      let top(e)=e.func()==heading and e.at("depth",default:1)==1
      let title(e)=if top(e){lower(number-text(e.body))}else{""}
      let start=nodes.position(e=>title(e) in ("method","methods","material and methods","materials and methods","methods and materials","methodology","patients and methods","experimental procedures"))
      let stop=if start==none{
        let p=nodes.position(e=>title(e) in ("results","results and discussion","discussion","conclusion","conclusions"))
        if p==none{nodes.len()}else{p}
      }else{
        let p=nodes.enumerate().find(((i,e))=>i>start and top(e))
        if p==none{nodes.len()}else{p.first()}
      }
      let emit()={if start==none{heading[Materials and methods]};add()}
      for (i,e) in nodes.enumerate(){if i==stop{emit()};e}
      if stop==nodes.len(){emit()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt)}else{s("bib_manual")}
  }
  let front()={
    if has(g("article_type")){text(size:12pt,style:"italic",g("article_type"));parbreak()}
    block(below:12pt,sticky:true,{set par(first-line-indent:0pt,justify:false,leading:5pt);text(size:16pt,weight:"bold",meta.title)})
    if authors.len()>0{
      block(below:8pt,text(weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a in correspond{super("*")}]).join(", ")))
      for (i,u) in units.enumerate(){block(above:3pt,[#super(str(i+1))#h(4pt)#u])}
      for a in authors{
        let address=a.at("address",default:"")
        let email=a.at("email",default:"")
        let current=a.at("present_address",default:"")
        let note=a.at("note",default:"")
        let orcid=a.at("orcid",default:"")
        if (address,email,current,note,orcid).any(has) and a not in correspond{
          block(above:2pt,[#a.name#if has(address){[; #address]}#if has(email){[; #link("mailto:"+email,email)]}#if has(current){[; Present address: #current]}#if has(note){[; #note]}#if has(orcid){[; ORCID: #orcid]}])
        }
      }
      if correspond.len()>0{
        block(above:7pt,below:4pt,{
          set par(first-line-indent:0pt,justify:false)
          for a in correspond{[\*#strong[Correspondence:] #a.name#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("email",default:"")){[; Email: #link("mailto:"+a.email,a.email)]} #if has(a.at("phone",default:"")){[; Tel: #a.phone]}#if has(a.at("fax",default:"")){[; Fax: #a.fax]}#if has(a.at("present_address",default:"")){[; Present address: #a.present_address]}#if has(a.at("note",default:"")){[; #a.note]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}];parbreak()}
          if has(g("contact_details")){g("contact_details")}
        })
      }else if has(g("contact_details")){block([#strong[Correspondence:] #g("contact_details")])}
      for k in ("author-note","author-notes","author-contact","present-address"){if has(s(k)){s(k);parbreak()}}
      if has(s("title-note")){s("title-note");parbreak()}
    }
    if has(s("abstract")){block(above:10pt,below:8pt,{set par(first-line-indent:0pt);[#strong[Abstract:] #s("abstract")]})}
    if meta.keywords_list.len()>0{block(below:7pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")) or (qfe and has(s("abstract"))){block(below:6pt,[#strong[JEL Codes:] #g("jel_codes")])}
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    block(journal)
    block(below:12pt,strong(meta.title))
    if named and authors.len()>0{block(below:10pt,authors.map(a=>a.name).join(", "))}
    if named and has(s("cover-letter")){s("cover-letter")}
    if named and has(s("reviewer-suggestions")){statement("reviewer-suggestions",[Suggested reviewers and editors])}
    if named and has(g("author_homepage")){block([#strong[Author homepage:] #g("author_homepage")])}
  }
  let supplements= (s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let supplement(with-refs:false)={
    heading(numbering:none)[Supplementary material]
    block(journal)
    block(below:10pt,strong(meta.title))
    if has(supplements){supplements}
    if with-refs{refs()}
  }
  if mode=="cover"{cover()}
  else if mode=="supplement"{supplement(with-refs:true)}
  else{
    set par.line(numbering:if g("line_numbers",d:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
    show figure:set par.line(numbering:none)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    front()
    statement("abbreviations",[Abbreviations])
    main-body()
    if has(s("figures")){statement("figures",[Figures])}
    if has(s("tables")){statement("tables",[Tables])}
    statement("figure-legends",[Additional figure captions])
    if named{statement("author-contributions",[Author contributions],required:qfe and authors.len()>1 and has(s("body")))}
    else{statement("author-contributions-blind",[Author contributions])}
    statement(if named{"ai-declaration"}else{"ai-declaration-blind"},[Use of Generative-AI tools declaration])
    if named{
      if has(s("acknowledgements")) or has(s("funding")) or has(s("body")){
        heading(numbering:none)[Acknowledgments]
        (s("acknowledgements"),s("funding")).filter(has).join([#parbreak()])
      }
    }else{statement("funding-blind",[Funding])}
    statement(if named{"competing-interests"}else{"competing-interests-blind"},[Conflict of interest],required:named and has(s("body")))
    statement(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    if named{statement("consortium-authors",[Consortium authors and affiliations])}
    statement("supplementary-caption",[Supplementary material captions])
    refs()
    if has(s("appendix")){
      counter(heading).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location()).first()
        block(above:12pt,below:6pt,sticky:true,[Appendix #numbering("A",n). #h.body])
      }
      set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first()),n))
      let nodes=s("appendix").at("children",default:(s("appendix"),))
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
      for e in nodes{if e.func()==heading and e.depth==1{counter(math.equation).update(0)};e}
    }
    if has(supplements){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(above:10pt,emph[Supplementary material is supplied separately.])}
    }
    if mode=="complete" and named and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(g("author_homepage"))){pagebreak(weak:true);cover()}
  }
}
