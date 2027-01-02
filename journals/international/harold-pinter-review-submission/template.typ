#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:0pt))
  show:oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if not meta.is_blind or k not in ("funding","competing-interests","author-contributions","data-availability","ethics","consent","ai-declaration","materials-availability","code-availability"){k}else{k+"-blind"},default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let review=g("article_type",d:"essay")!="essay"
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:false))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Image])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:(x:none,y:.45pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let title-page(author-details:false)={
    if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
    if named{
      let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=a.map(units).flatten().dedup()
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      let fallback=a.find(x=>has(x.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      if a.len()>0{
        block(width:100%,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(all.position(v=>v==u)+1)).join(","))}#if x in contacts{super("*")}]).join(", "))
        for (i,u) in all.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for x in a{
          let values=("department","location","address","email","orcid","present_address").map(k=>x.at(k,default:"")).filter(has).dedup()
          if values.len()>0{block(width:100%,[#if x in contacts{[Corresponding author: ]}#x.name: #values.join(", ")])}
          if has(x.at("note",default:"")){block(x.note)}
        }
      }
      s("contact-details")
      if author-details{sec("author-biographies",[Author biography])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    let entries=slots.at("bib_entries",default:())
    let manual=s("bib_manual")
    let manual-count=if has(manual){1+manual.at("children",default:()).filter(c=>c.func()==parbreak).len()}else{0}
    let count=entries.len()+manual-count
    heading(numbering:none,outlined:false,if count==1{[Work Cited]}else{[Works Cited]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{manual}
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
      pdf.artifact([#metadata(x)<hpr-art>])
      if not source-only{block(width:100%,[#text("<")#if f.kind==table{[Table]}else{[Image]}#if x.n!=none{[ #x.n]}#text(">")])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],alt:()))<hpr-art>])
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hpr-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let table-body(doc)=context{
    let start=here()
    counter("hpr-table-note").update(0)
    {
      show footnote:f=>{
        counter("hpr-table-note").step()
        context{
          let mark=numbering("a",counter("hpr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<hpr-table-note>]
        }
      }
      doc
    }
    context for m in query(selector(<hpr-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:f=>context{
    if not query(<hpr-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<hpr-hidden-note>).any(m=>m.value==f.note.location()) and not query(<hpr-endnote>).any(m=>m.value.origin==f.note.location()){f}
  }
  let note-body(doc)={
    show footnote:f=>context{
      if review{
        pdf.artifact([#metadata(f.location())<hpr-hidden-note>])
        [ (#f.body)]
      }else{
        counter("hpr-endnote").step()
        context{
          let n=counter("hpr-endnote").get().first()
          [#metadata((n:n,body:f.body,origin:f.location()))<hpr-endnote>#link(label("hpr-note-"+str(n)),super(str(n)))]
        }
      }
    }
    doc
  }
  let endnotes()=context{
    let notes=query(<hpr-endnote>).map(m=>m.value)
    if notes.len()>0{
      heading(numbering:none,outlined:false,if notes.len()==1{[Note]}else{[Notes]})
      for n in notes{block(width:100%,[#metadata(none)#label("hpr-note-"+str(n.n))#super(str(n.n)) #n.body])}
    }
  }
  let caption(x)=if x.title!=none or x.n!=none{
    let name=if x.kind==table{[Table]}else{[Image]}
    block(width:100%,below:6pt,sticky:true,[#strong[#name#if x.n!=none{[ #x.n]}.] #if x.title!=none{x.title}])
  }
  let alt-line(x)={
    if x.alt.len()>0{block(width:100%,above:3pt,[#text("<alt text>") #x.alt.join("; ")])}
    else if not has(s("alt-text")){block(width:100%,above:3pt,[#text("<alt text>") Alternative description not provided.])}
  }
  let art(kind,original:false)=context{
    let items=query(<hpr-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{
      if not original{heading(numbering:none,outlined:false,if kind==table{[Tables]}else{[Images]})}
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        if kind==table{table-body({caption(x);alt-line(x);x.body;if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}})}
        else{caption(x);alt-line(x);if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};align(center,x.body);x.footnotes}
      }
    }
  }
  let alt-extra()={if has(s("alt-text")){sec("alt-text",[Alternative text and extended descriptions])}}
  let appendix()=if has(s("appendix")){
    show:oni-figures.with(layout:p=>{
      let parts={p.words;if p.above{p.captions;v(6pt,weak:true)};p.body;if not p.above{v(6pt,weak:true);p.captions};if p.note!=none{block(p.note)}}
      if p.kind==table{table-body(parts)}else{
        parts
        if p.kind==image{alt-line((alt:image-alts(p.body).filter(x=>x not in (none,"") and (p.title==none or x!=number-text(p.title))).dedup(),))}
        p.footnotes
      }
    })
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
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let source()={s("body");s("tables");s("figures")}
  if mode=="title-page"{title-page(author-details:true);return}
  if mode=="bio"{if named{sec("author-biographies",[Author biography])};return}
  if mode=="cover-letter"{if named{title-page(author-details:true);s("cover-letter")};return}
  if mode=="appendix"{note-body(appendix());endnotes();return}
  if mode=="supplement"{sec("supplementary",[Supplementary material]);return}
  if mode in ("tables","figures","captions"){
    collect(source(),source-only:true)
    if mode=="captions"{
      context for x in query(<hpr-art>).map(m=>m.value){caption(x);alt-line(x);if x.note!=none{block(x.note)}}
    }else{art(if mode=="tables"{table}else{image},original:true)}
    alt-extra()
    return
  }
  title-page()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  {
    show heading:set align(left)
    show heading:set text(weight:"bold")
    set par(first-line-indent:(amount:.5in,all:true))
    note-body(collect(source()))
  }
  if mode=="complete"{note-body(appendix())}
  else if has(s("appendix")){block[Appendixes are submitted separately.]}
  if named{sec("acknowledgements",[Acknowledgments])}
  for (k,l) in (("funding",[Funding]),("competing-interests",[Competing interests]),("author-contributions",[Author contributions]),("data-availability",[Data availability]),("ethics",[Ethics approval]),("consent",[Consent]),("ai-declaration",[AI use declaration]),("materials-availability",[Materials availability]),("code-availability",[Code availability])){sec(k,l)}
  endnotes()
  refs()
  if mode=="complete"{
    art(table);art(image);alt-extra()
    if named{sec("author-biographies",[Author biography]);sec("cover-letter",[Cover letter])}
    sec("supplementary",[Supplementary material])
  }else{
    if named and has(s("author-biographies")){block[The author biography is supplied separately.]}
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
  }
}
