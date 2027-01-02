#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  set heading(numbering:"1.1")
  show heading:set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)):set text(size:12pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v}
  let title()={
    block(width:100%,sticky:true,below:8pt,text(size:16pt,weight:"bold",top-edge:1em,meta.title))
    if named{
      let marked=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
      block(width:100%,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          for u in units(a){
            let j=orgs.position(v=>v==u)+1
            if authors.position(b=>u in units(b))==i{footnote(numbering:n=>str(j),u)}else{super(str(j))}
          }
          if a in contacts{
            if a==contacts.first(){
              footnote(numbering:n=>"*",contacts.map(b=>[#b.name#if has(b.at("email",default:"")){[ — #b.email]}]).join(linebreak()))
            }else{super("*")}
          }
        }
      })
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:24pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let b=s("appendix")
    if not b.at("children",default:(b,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    b
  }
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<ajs-art>])
      if not source-only{
        block(width:100%,above:6pt,below:6pt,[Insert #item.supplement #item.n here.])
        if has(item.title){block(width:100%,[#strong([#item.supplement #item.n.]) #item.title])}
        if has(item.note){block(item.note)}
        if has(item.translated){block(item.translated)}
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<ajs-art>])
      if not source-only{block[Uncaptioned table is supplied separately.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ajs-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<ajs-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,p) in query(<ajs-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table and has(p.title){block(width:100%,sticky:true,[#strong([#p.supplement #p.n.]) #p.title])}
      align(center,p.body)
      if kind==image and has(p.title){block(width:100%,[#strong([#p.supplement #p.n.]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true);replay(if mode=="tables"{table}else{image});return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="supplement"{field([Supplementary information],s("supplementary"));refs();return}
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document",number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  title()
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  if mode=="main"{capture(body())}else{body()}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgements]
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
  }
  heading(numbering:none)[Author Contributions]
  s(if named{"author-contributions"}else{"author-contributions-blind"})
  if has(s(if named{"data-availability"}else{"data-availability-blind"})) or has(s("supplementary-list")){
    heading(numbering:none)[Data and Supplementary Information]
    s(if named{"data-availability"}else{"data-availability-blind"});s("supplementary-list")
  }
  field([Conflict of Interest],s(if named{"competing-interests"}else{"competing-interests-blind"}))
  refs()
  field([Figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);field([Supplementary information],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary information is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
