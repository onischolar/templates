#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:25mm,bottom:50mm,left:25mm,right:25mm),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:it=>context{
    block(width:100%,sticky:true,above:13.8pt,below:13.8pt,{
      set text(size:12pt,weight:if it.level>=3{"regular"}else{"bold"})
      set par(first-line-indent:0pt,justify:false)
      let title=if it.level==1{upper(it.body)}else{it.body}
      if it.numbering!=none{
        let num=numbering(it.numbering,..counter(heading).at(it.location()))
        grid(columns:(if it.level==1{9mm}else{14mm},1fr),[#num#if it.level==1{[.]}],title)
      }else{title}
    })
  }
  set list(marker:[–])
  set math.equation(numbering:"(1)")
  show:oni-figures
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let front(summary:false)={
    if summary{v(12pt)}
    if has(meta.title){block(width:100%,align(center,text(size:14pt,weight:"bold",meta.title)));v(13.8pt)}
    if named and authors.len()>0{
      let countries=g("author_countries").split(";")
      block(width:100%,align(center,text(weight:"bold",authors.enumerate().map(((i,a))=>{
        let c=countries.at(i,default:if countries.len()==1{countries.first()}else{""})
        [#a.name#if has(c){[, #c]}]
      }).join(", "))))
      v(27.6pt)
    }
  }
  let summary=has(s("abstract")) or has(s("abstract-other")) or meta.keywords_list.len()>0
  if summary{
    front(summary:true)
    if meta.keywords_list.len()>0{block(width:100%,[ #strong[Key words:] #meta.keywords_list.join(", ") ]);v(27.6pt)}
    if has(s("abstract")){heading(numbering:none)[SUMMARY];s("abstract")}
    if has(s("abstract-other")){heading(numbering:none,if has(g("summary_other_title")){g("summary_other_title")}else{[SUMMARY]});s("abstract-other")}
  }
  let body-present=("body","appendix","bibliography","bib_manual","tables","figures","author-bio","supplementary","acknowledgements","funding","author-contributions","anonymous-author-contributions","competing-interests","anonymous-competing-interests","ethics","anonymous-ethics","data-availability","anonymous-data-availability","ai-use","anonymous-ai-declaration").any(k=>has(s(k))) or (named and (g("contact_address"),g("contact_phone"),g("contact_website")).any(has))
  if summary and body-present{pagebreak(weak:true)}
  if not summary or body-present{
    front()
    s("body");s("tables");s("figures")
    if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
    sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
    sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
    sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
    sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
    sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
    if has(s("appendix")){
      let mat=s("appendix")
      let parts=if mat.has("children"){mat.children}else{(mat,)}
      let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
        let letter=numbering("A",i+1)
        counter(math.equation).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        {
          set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show heading.where(level:1):it=>block(width:100%,above:13.8pt,below:13.8pt,sticky:true,text(size:12pt,weight:"bold",[APPENDIX #letter. #upper(it.body)]))
          if cuts.len()==0{heading(level:1)[Additional material]}
          parts.slice(start,end).join()
        }
      }
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[REFERENCES]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:0pt)}else{s("bib_manual")}
    }
    if named{
      sec("author-bio",[BIOGRAPHICAL NOTES])
      if authors.len()>0 or (g("contact_address"),g("contact_phone"),g("contact_website")).any(has){
        heading(numbering:none)[CONTACTS]
        for a in authors{
          block(width:100%,above:6pt,below:6pt,{
            set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
            a.name;linebreak()
            for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){u;linebreak()}
            if has(a.at("email",default:"")){[Email: #a.email]}
          })
        }
        if has(g("contact_address")){g("contact_address");linebreak()}
        if has(g("contact_phone")){[Tel. #g("contact_phone")];linebreak()}
        if has(g("contact_website")){[Web site: #g("contact_website")]}
      }
    }
    sec("supplementary",[Supplementary material])
  }
}
