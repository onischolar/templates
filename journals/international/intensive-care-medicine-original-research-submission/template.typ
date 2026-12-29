#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode")
  let complete=mode=="complete"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:2.5pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:4pt,y:3pt))
  show footnote.entry:e=>context if not query(<icm-local-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-with-notes(body,id,note:none)={
    counter("icm-table-note").update(0)
    context{
      {
        show footnote:f=>{
          counter("icm-table-note").step()
          context{
            let mark=numbering("a",counter("icm-table-note").get().first())
            [#super(mark)#metadata((id:id,loc:f.location(),mark:mark,body:f.body))<icm-local-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      context for item in query(<icm-local-note>).filter(m=>m.value.id==id){
        block(width:100%,above:3pt,[#super(item.value.mark) #item.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table {
      p.words
      p.captions
      table-with-notes(p.body,p.number,note:p.note)
      p.footnotes
    }else if p.kind==image{
      p.body
      block(width:100%,above:5pt,[#strong(p.number) #p.title])
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  show table:set footnote(numbering:"a")
  show table.cell:set par(leading:2.5pt,spacing:4pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show regex("[!-~]{61,}"): t=>t.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let conflict=safe("competing-interests")
  let conflict-statement=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare that they have no conflict of interest.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.5pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let title-page()={
    if has(meta.title){block(below:10pt,text(size:15pt,weight:"bold",meta.title))}
    pair([Running title],g("running_title"))
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      let addresses=g("author_addresses").split(";")
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u#if has(addresses.at(i,default:"")){[; #addresses.at(i)]}];parbreak()}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],ca.map(a=>a.name).join(", "))
      pair([E-mail],if has(g("correspondence_email")){g("correspondence_email")}else{ca.at(0,default:(:)).at("email",default:"")})
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      s("correspondence")
    }
    pair([Conflict of interest],conflict-statement)
  }
  let abstract-part()={
    let parts=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(((k,l))=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let art-source()={s("body");s("figures")}
  let figures-proof()={
    context{
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        if p!=none{pdf.artifact([#metadata((n:p.number,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<icm-art>])}
      }
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,figure.where(kind:table)):none
      show footnote:_=>[]
      pdf.artifact(art-source())
    }
    context for (i,p) in query(<icm-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,p.body)
      block(width:100%,[#strong(p.n) #p.title])
      if has(p.translated){p.translated}
      if has(p.note){p.note}
      p.footnotes
    }
  }
  let supplement()={
    if has(s("appendix")){
      heading(numbering:none,[Electronic supplementary material])
      set heading(numbering:"A.1")
      s("appendix")
      refs()
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="figures"{figures-proof();field([Figure captions],s("figure-legends"))}
  else if mode=="supplement"{supplement()}
  else if mode=="cover-letter"{if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="social-summary"{field([Tweet],s("tweet"))}
  else{
    title-page()
    if (has(meta.title) or authors.len()>0) and (has(s("abstract")) or has(s("body")) or has(s("abstract-purpose"))){pagebreak(weak:true)}
    abstract-part()
    field([Take-home message],s("take-home-message"))
    s("body")
    field([Acknowledgments],safe("acknowledgements"))
    field([Funding],safe("funding"))
    field([Ethical approval],safe("ethics-statement"))
    field([Consent to participate],safe("consent-statement"))
    field([Consent for publication],safe("consent-for-publication"))
    field([Data availability],safe("data-availability"))
    field([Code availability],safe("code-availability"))
    field([Authors' contributions],safe("author-contributions"))
    field([Conflict of interest],conflict-statement)
    refs()
    field([Figures],s("figures"))
    field([Figure captions],s("figure-legends"))
    field([Tables],s("tables"))
    if complete{
      if has(s("appendix")){heading(numbering:none,[Electronic supplementary material]);{set heading(numbering:"A.1");s("appendix")}}
      field([Tweet],s("tweet"))
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("appendix")){block(above:6pt,emph[Electronic supplementary material is submitted separately.])}
    }
  }
}
