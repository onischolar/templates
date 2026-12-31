#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let tr=meta.lang_code=="tr"
  let l(en,turkish)=if tr{turkish}else{en}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Şekil]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Tablo]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,strong(value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([The authors declare no competing interests.],[Yazarlar çıkar çatışması olmadığını beyan eder.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([No funding was received.],[Finansal destek alınmamıştır.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([References],[Kaynaklar]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let support()=if named{
    field(l([Financial disclosure],[Finansal destek]),fund)
    field(l([Conflict of interest],[Çıkar çatışması]),conflict-value)
    field(l([Acknowledgments],[Teşekkür]),s("acknowledgements"))
  }
  let title-page()={
    title()
    if has(g("translated_title")){set text(lang:"tr");title(value:g("translated_title"))}
    pair(l([Word count],[Kelime sayısı]),g("word_count"))
    
    if named {
      for a in authors {
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      pair(l([Academic degrees],[Akademik dereceler]),g("author_degrees"))
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair(l([Corresponding author],[Sorumlu yazar]),a.name)
        pair([Email],a.at("email",default:""))
      }
      pair(l([Address],[Adres]),g("correspondence_address"))
      pair(l([Telephone],[Telefon]),g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Email],[E-posta]),g("correspondence_email"))}
      field(l([Conference presentation],[Kongre sunumu]),s("presentation"))
      if has(fund){[*Financial disclosure:* #footnote(fund)];parbreak()}
      field([Conflict of interest],conflict-value)
      field([Acknowledgments],s("acknowledgements"))
    }
    field([Abbreviations],s("abbreviations"))
    if meta.keywords_list.len()>0{pair(l([Keywords],[Anahtar kelimeler]),meta.keywords_list.join(", "))}
    pair(l([Running title],[Kısa başlık]),g("short_title"))
    
  }
  let abstracts()={
    let groups=((l([Objective],[Amaç]),"abstract-objective"),(l([Materials and Methods],[Gereç ve Yöntem]),"abstract-methods"),(l([Results],[Bulgular]),"abstract-results"),(l([Conclusion],[Sonuç]),"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,l([Abstract],[Öz]))
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        if has(s(k)) or (k=="abstract-objective" and has(s("abstract-background"))){
          pair(label,[#s(k) #if k=="abstract-objective"{s("abstract-background")}])
        }
      }
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair(l([Conclusion],[Sonuç]),s("abstract-conclusions"))}
    }
    if meta.keywords_list.len()>0{pair(l([Keywords],[Anahtar kelimeler]),meta.keywords_list.join(", "))}
    if has(s("abstract-translated")){set text(lang:"tr");field([Özet],s("abstract-translated"));pair([Anahtar kelimeler],g("translated_keywords"))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=((l([Introduction],[Giriş]),"introduction",([Introduction],[Giriş])),(l([Materials and Methods],[Gereç ve Yöntem]),"methods",([Materials and Methods],[Material and Methods],[Methods],[Gereç ve Yöntem])),(l([Results],[Bulgular]),"results",([Results],[Bulgular])),(l([Discussion],[Tartışma]),"discussion",([Discussion],[Tartışma])),(l([Study Limitations],[Çalışmanın Kısıtlılıkları]),"limitations",([Study Limitations],[Limitations],[Çalışmanın Kısıtlılıkları])),(l([Conclusion],[Sonuç]),"conclusion",([Conclusion],[Conclusions],[Sonuç])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field(l([Ethical approval],[Etik kurul onayı]),s(if meta.is_blind{"ethics-blind"}else{"ethics"}))
      field(l([Informed consent],[Bilgilendirilmiş onam]),s(if meta.is_blind{"consent-blind"}else{"consent"}))
      field(l([Statistics],[İstatistik]),s("statistics"))
      field(l([AI in the research],[Araştırmada yapay zekâ]),s("ai-methods"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if mode=="complete"{[is included in the display pages following the references.]}else if kind==table{[is supplied separately. Select Separate tables.]}else{[is supplied separately. Select Separate figures.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:l([Table],[Tablo]),body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#l([Unnumbered table],[Numarasız tablo]) #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or mode not in ("tables","figures","legends")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{cap;p.body}
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #l([Appendix],[Ek]) #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:l([Appendix],[Ek]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#l([Appendix],[Ek])]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field(l([Supplementary material],[Ek materyal]),s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{
    title(value:l([Cover letter],[Editöre sunum]))
    title()
    if named{
      field(l([Cover letter],[Editöre sunum]),s("cover-letter"))
      support()
      field(l([Statistical review],[İstatistiksel değerlendirme]),s("statistical-review"))
    }
  }
  else if mode=="contributors"{
    title(value:l([Contributors' statement],[Yazar katkıları]))
    title()
    if named{field(l([Author contributions],[Yazar katkıları]),s("author-contributions"))}
  }
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field(l([Figure legends],[Şekil açıklamaları]),s("figure-legends"))}
  }
  else{
    if named and mode=="complete"{title-page();pagebreak(weak:true)}
    title()
    if has(g("translated_title")){set text(lang:"tr");title(value:g("translated_title"))}
    if named and mode!="complete"{
      for a in authors{a.name;parbreak()}
      for u in orgs{u;parbreak()}
    }
    abstracts()
    capture(sections())
    capture({s("tables");s("figures")},notices:false)
    field(l([Data availability],[Veri kullanılabilirliği]),s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    if has(conflict-value){field([Conflict of Interest Statement],conflict-value)}
    field(l([Declaration Regarding the Use of AI and AI-Assisted Technologies],[Yapay Zekâ ve Yapay Zekâ Destekli Teknolojilerin Kullanımına İlişkin Beyan]),s("ai-declaration"))
    refs()
    if mode=="complete"{replay(table);replay(image)}else{
      if has(s("tables")){block([Table content is supplied separately. Choose Separate tables.])}
      if has(s("figures")){block([Figure content is supplied separately. Choose Separate figures.])}
      replay(image,legend:true)
    }
    field(l([Figure legends],[Şekil açıklamaları]),s("figure-legends"))
    if mode=="complete"{supplement()}
    else if has(s("appendix")) or has(s("supplementary")){block(width:100%,above:lead,[#l([Supplementary material is provided separately. Choose Supplementary material.],[Ek materyal ayrı sunulur. Ek materyal seçeneğini kullanın.])])}
    if named and mode=="complete"{field(l([Author contributions],[Yazar katkıları]),s("author-contributions"));field(l([Cover letter],[Editöre sunum]),s("cover-letter"));field(l([Statistical review],[İstatistiksel değerlendirme]),s("statistical-review"))}
  }
}
