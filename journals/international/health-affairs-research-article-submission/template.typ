#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",d:"complete")
  let named=not meta.is_blind and mode in ("complete","main","cover")
  let people=if named{meta.authors}else{()}
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let alt-text(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(alt-text).join("")}else if c.has("body"){alt-text(c.body)}else{""}
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let note-bodies(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(note-bodies).flatten()+note-bodies(c.at("body",default:none))}
  let meaningful-alt(body,title,alt)=((alt,)+image-alts(body)).filter(v=>v not in (none,"") and v!=alt-text(title)).dedup()
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let statement(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let title()=block(width:100%,sticky:true,below:15.6pt,strong(meta.title))
  let order()={
    let all=query(<ha-art>).map(x=>x.value+(key:if x.value.loc==none{x.value.at("raw-id",default:x.location())}else{x.value.loc}))
    let locs=all.map(x=>x.key)
    let mentions=query(ref).map(r=>r.element).filter(e=>e!=none and e.func()==figure and e.kind in (image,table)).map(e=>e.location()).filter(x=>x in locs).dedup()
    let sequence=mentions+locs.filter(x=>x not in mentions)
    sequence.map(x=>all.find(z=>z.key==x))
  }
  let exhib-number(f)={let p=order().position(x=>x.loc==f.location());if p==none{none}else{p+1}}
  let app-number(f)={let p=query(<ha-appendix-art>).position(x=>x.value==f.location());if p==none{none}else{p+1}}
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table){
      let n=exhib-number(e)
      if n!=none{link(e.location(),[Exhibit #n])}else{let a=app-number(e);if a!=none{link(e.location(),[Appendix Exhibit A#a])}else{r}}
    }else{r}
  }
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Liberation Mono",)+mono-stack,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:(x:5pt,y:3pt))
  show table.cell:set text(font:latin-serif,size:10pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let identities()=if named{
    if people.len()>0{block(width:100%,people.map(a=>a.name).join(", "))}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      let info=units+((a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:""),a.at("present_address",default:""))).filter(has)
      if info.len()>0{block(width:100%,[#a.name: #info.join([; ])])}
    }
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none,alt:f.at("alt",default:none))}else{p}
      pdf.artifact([#metadata((loc:f.location(),kind:f.kind,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:v.at("alt",default:f.at("alt",default:none))))<ha-art>])
      if not only and markers{let n=exhib-number(f);block(width:100%,[#if n!=none{[Exhibit #n]}else{[Exhibit]} about here.])}
    }
    show table:t=>pdf.artifact({
      counter("ha-raw-exhibit").step()
      context{
        let key="raw-table-"+str(counter("ha-raw-exhibit").get().first())
        pdf.artifact([#metadata((loc:none,raw-id:key,kind:table,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<ha-art>])
        if not only and markers{
          let n=order().position(x=>x.key==key)
          block(width:100%,[#if n!=none{[Exhibit #str(n+1)]}else{[Exhibit]} about here.])
        }
      }
    })
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(ref,heading,math.equation,raw,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      doc
    }else{doc}
  }
  let body(only:false)=if only{capture(s("abstract"),only:true);capture(s("body"),only:true);if has(s("tables")){capture(s("tables"),only:true)};if has(s("figures")){capture(s("figures"),only:true)}}else{capture(s("body"));if has(s("tables")){capture(s("tables"),markers:false)};if has(s("figures")){capture(s("figures"),markers:false)}}
  let exhibit-list()=context if order().len()>0{
    pagebreak(weak:true);heading(numbering:none)[Exhibit list]
    for (i,p) in order().enumerate(){
      block(width:100%,sticky:true,[*EXHIBIT #str(i+1) (#if p.kind==table{[table]}else{[figure]})*])
      [*Caption:* #if p.title!=none{p.title}]
      if p.translated!=none{p.translated}
      parbreak()
      [*Source/Notes:* #if p.note!=none{p.note}]
      if p.kind==table{for (j,note) in note-bodies(p.body).dedup().enumerate(){parbreak();[#super(numbering("a",j+1)) #note]}}
      parbreak()
      if p.kind==image{
        let a=meaningful-alt(p.body,p.title,p.alt)
        [*Alt text:* #if a.len()>0{a.join("; ")}else{[Description required.]}]
        parbreak()
      }
      let long=m("exhibit_"+str(i+1)+"_long_description")
      if has(long){[*Long description:* #long];parbreak()}
    }
    for i in range(order().len()+1,6){let long=m("exhibit_"+str(i)+"_long_description");if has(long){[*Exhibit #i long description:* #long];parbreak()}}
    if has(s("exhibit-notes")){s("exhibit-notes")}
  }else if has(s("exhibit-notes")) or range(1,6).any(i=>has(m("exhibit_"+str(i)+"_long_description"))){heading(numbering:none)[Exhibit list];for i in range(1,6){let long=m("exhibit_"+str(i)+"_long_description");if has(long){[*Exhibit #i long description:* #long];parbreak()}};if has(s("exhibit-notes")){s("exhibit-notes")}}
  let tables()=context{
    let all=order()
    for (i,p) in all.enumerate().filter(z=>z.last().kind==table){
      pagebreak(weak:true)
      block(width:100%,sticky:true,[*Exhibit #str(i+1).* #if p.title!=none{p.title}])
      let notes=note-bodies(p.body).dedup()
      {
        show footnote:f=>{let pos=notes.position(x=>x==f.body);if pos!=none{super(numbering("a",pos+1))}else{[ (#f.body)]}}
        p.body
      }
      if p.note!=none{block(width:100%,[Source/Notes: #p.note])}
      for (j,note) in notes.enumerate(){block(width:100%,[#super(numbering("a",j+1)) #note])}
    }
  }
  let figures()=context for (i,p) in order().enumerate().filter(z=>z.last().kind==image){
    if mode!="figures" or i!=order().position(x=>x.kind==image){pagebreak(weak:true)}
    block(width:100%,sticky:true,[*Exhibit #str(i+1).* #if p.title!=none{p.title}])
    align(center,p.body)
    if p.note!=none{block(width:100%,[Source/Notes: #p.note])}
    let a=meaningful-alt(p.body,p.title,p.alt)
    if a.len()>0{block(width:100%,[Alt text: #a.join("; ")])}
    let long=m("exhibit_"+str(i+1)+"_long_description")
    if has(long){block(width:100%,[Long description: #long])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none)[Endnotes]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let appendix(hidden:false)=if has(s("appendix")){
    set text(font:latin-serif,size:12pt)
    set par(leading:7pt,spacing:7pt)
    if not hidden{heading(numbering:none)[Appendix]}
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      pdf.artifact([#metadata(f.location())<ha-appendix-art>])
      if not hidden{
        let p=oni-parts(f);let body=if p==none{f.body}else{p.body};let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title};let n=app-number(f)
        if f.kind==table{block(width:100%,sticky:true,[*Appendix Exhibit A#n.* #if cap!=none{cap}]);body}else{body;block(width:100%,[*Appendix Exhibit A#n.* #if cap!=none{cap}])}
        if p!=none and p.note!=none{p.note}
      }
    }
    if hidden{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(ref,heading,math.equation,raw,list,enum,parbreak,quote,line,rect,table):none
      show footnote:none
      s("appendix")
    }else{s("appendix")}
  }
  if mode=="figures"{body(only:true);appendix(hidden:true);heading(numbering:none)[Exhibits];figures()}
  else if mode=="appendix"{appendix();refs()}
  else if mode=="cover"{title();identities();if named{section([Cover letter],"cover-letter");statement([AI disclosure],safe("ai-disclosure"));section([Funding],"funding");section([Acknowledgments],"acknowledgements");section([Disclosures],"disclosure");section([Disclaimers],"disclaimers")}}
  else{
    title();identities()
    if mode=="complete"{if has(m("word_count")){[Word count: #m("word_count")];parbreak()};if has(m("exhibit_count")){[Exhibit count: #m("exhibit_count")];parbreak()}}
    section([Abstract],"abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    body()
    statement([Research ethics],safe("ethics"))
    if (named and has(s("acknowledgements"))) or has(safe("ai-disclosure")){heading(numbering:none)[Acknowledgments];if named and has(s("acknowledgements")){s("acknowledgements");parbreak()};if has(safe("ai-disclosure")){[*AI disclosure:* #safe("ai-disclosure")];parbreak()}}
    if named{section([Funding],"funding");section([Disclosures],"disclosure");section([Disclaimers],"disclaimers")}
    refs();exhibit-list();tables()
    if mode=="complete"{figures();if has(s("appendix")){pagebreak(weak:true);appendix()};if named{section([Cover letter],"cover-letter")}}
    else if has(s("appendix")){appendix(hidden:true);[Appendix material is supplied separately.];parbreak()}
  }
}
