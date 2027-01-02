#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let s(k)=slots.at(if not named and k in ("data-availability","competing-interests","funding","author-contributions","ethics","consent","ai-declaration","materials-availability","code-availability"){k+"-blind"}else{k},default:none)
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:false))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong([#it.body.]) ]
  show heading.where(level:5):it=>[#strong(emph([#it.body.])) ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:(x:none,y:.45pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let title-page()={
    block(width:100%,[*Word count:* #g("word_count")])
    if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
    if named{
      let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=a.map(units).flatten().dedup()
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      let fallback=a.find(x=>has(x.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      if a.len()>0{
        block(width:100%,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(all.position(v=>v==u)+1)).join(","))}#if x in contacts{super("*")}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}#if has(x.at("note",default:"")){footnote(x.note)}]).join(", "))
        for (i,u) in all.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for x in a{
          let values=("department","location","address","email","orcid").map(k=>x.at(k,default:"")).filter(has).dedup()
          if values.len()>0{block(width:100%,[#if x in contacts{[Corresponding author: ]}#x.name: #values.join(", ")])}
        }
      }
      s("contact-details")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References Cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let details(f)={
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let alts=(image-alts(v.body)+(f.at("alt",default:none),)).filter(x=>x not in (none,"") and (v.title==none or x!=number-text(v.title))).dedup()
    (kind:f.kind,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:alts)
  }
  let collect(doc,source-only:false)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let x=details(f)
      pdf.artifact([#metadata(x)<am-art>])
      if not source-only{block(width:100%,[#f.supplement#if x.n!=none{[ #x.n]} appears at the end of the manuscript.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],alt:()))<am-art>])
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<am-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let table-body(doc)=context{
    let start=here()
    counter("am-table-note").update(0)
    {
      show footnote:f=>{
        counter("am-table-note").step()
        context{
          let mark=numbering("a",counter("am-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<am-table-note>]
        }
      }
      doc
    }
    context for m in query(selector(<am-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:f=>context{
    if not query(<am-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<am-hidden-note>).any(m=>m.value==f.note.location()) and not query(<am-endnote>).any(m=>m.value.origin==f.note.location()){f}
  }
  let endnotes()=context{
    let notes=query(<am-endnote>).map(m=>m.value)
    if notes.len()>0{
      heading(numbering:none,outlined:false)[Endnotes]
      for n in notes{block(width:100%,[#metadata(none)#label("am-note-"+str(n.n))#super(str(n.n)) #n.body])}
    }
  }
  let caption-text(x)=if x.title!=none or x.n!=none{
    let name=if x.kind==table{[Table]}else{[Figure]}
    let title=if x.title==none{[]}else{{
      show regex("[(][a-z][)]"):p=>strong(p)
      x.title
    }}
    block(width:100%,below:6pt,sticky:true,[#strong[#name#if x.n!=none{[ #x.n]}.] #title])
  }
  let caption-list()=context{
    let items=query(<am-art>).map(m=>m.value)
    if items.any(x=>x.kind==image) or has(s("figure-legends")){
      heading(numbering:none,outlined:false)[Figure Captions]
      for x in items.filter(y=>y.kind==image){caption-text(x);if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
      s("figure-legends")
    }
    if items.len()>0 or has(s("alt-text")){
      heading(numbering:none,outlined:false)[Alt text for figures/tables]
      let supplied=number-text(s("alt-text"))
      s("alt-text")
      for x in items{
        let name=if x.kind==table{[Table]}else{[Figure]}
        let label=number-text(name)+if x.n==none{""}else{" "+number-text(x.n)}
        let listed=x.n!=none and supplied.contains(label+".")
        if not listed{
          if x.alt.len()>0{block(width:100%,[#name#if x.n!=none{[ #x.n]}. #x.alt.join("; ")])}
          else{block(width:100%,[#name#if x.n!=none{[ #x.n]}. Alternative text not provided. Add a description for readers who cannot see this item.])}
        }
      }
    }
  }
  let art(kind,original:false)=context{
    let items=query(<am-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{
      if not original{heading(numbering:none,outlined:false,if kind==table{[Tables]}else{[Figures]})}
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        if kind==table{
          table-body({caption-text(x);x.body;if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}})
        }else{align(center,x.body)}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join(),levels:(4,5))
      }
    }
  }
  let content()={if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))};s("tables");s("figures");appendix()}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{if named{title-page();s("cover-letter")};return}
  if mode=="supplement"{sec("supplementary",[Online Materials]);return}
  if mode in ("tables","figures","legends"){
    collect(content(),source-only:true)
    if mode=="legends"{caption-list()}else{art(if mode=="tables"{table}else{image},original:true)}
    return
  }
  title-page()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  {
    show footnote:f=>context{
      counter("am-endnote").step()
      context{
        let n=counter("am-endnote").get().first()
        [#metadata((n:n,body:f.body,origin:f.location()))<am-endnote>#link(label("am-note-"+str(n)),super(str(n)))]
      }
    }
    collect(content())
  }
  sec("data-availability",[Data Availability])
  if (named and has(s("acknowledgements"))) or has(s("funding")){
    heading(numbering:none,outlined:false)[Acknowledgments and Funding]
    if named{s("acknowledgements")}
    s("funding")
  }
  for (k,label) in (("author-contributions",[Author contributions]),("materials-availability",[Materials availability]),("code-availability",[Code availability]),("ethics",[Ethics approval]),("consent",[Consent]),("ai-declaration",[AI use declaration])){
    sec(k,label)
  }
  sec("competing-interests",[Competing Interests])
  refs()
  endnotes()
  caption-list()
  art(table)
  art(image)
  if mode=="complete"{
    sec("supplementary",[Online Materials])
    if named{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block[Online Materials are supplied separately.]}
    if named and has(s("cover-letter")){block[The cover letter is supplied separately.]}
  }
}
