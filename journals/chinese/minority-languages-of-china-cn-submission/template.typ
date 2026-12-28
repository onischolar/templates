#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let serif=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let hei=latin-serif.slice(0,2)+zh-sans
  let value(k)=meta.at(k,default:none)
  let filled(v)=v!=none and v!=""
  let named=not meta.is_blind
  let pitch=15.25pt
  let authors=if named {meta.authors}else{()}
  let title-note=if named {value("title_note")}
  let author-key=if named and filled(value("correspondence_name")) {value("correspondence_name").split(regex("[；;]"))}else{()}
  let contacts=authors.filter(a=>a.name in author-key)
  let title-star(i)="*"
  let mail-star(i)=if filled(title-note) {"**"}else{"*"}
  let opt(k)=slots.at(k,default:none)
  let boxtext(body,sz:10.5pt,font:serif,space:pitch,indent:0pt,lang:"zh",just:false)={
    set text(font:font,size:sz,lang:lang,top-edge:sz,bottom-edge:0pt)
    set par(leading:space - sz,spacing:space - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let kw(en:false)=if en {meta.keywords_en_list}else{meta.keywords_list}
  let zhband(name,body)=if filled(body) {
    block(width:100%,sticky:false,inset:(x:41.4pt),boxtext([
      #text(font:hei,weight:"bold",name)#h(10.35pt)#body
    ],font:kai,just:true))
  }
  let enband(name,body)=if filled(body) {
    block(width:100%,boxtext([#strong(name)#h(10.35pt)#body],font:latin-serif,lang:"en"))
  }
  let running=if filled(value("running_title")) {value("running_title")}else{meta.title}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:44mm,bottom:43mm,x:32mm),header-ascent:7.66mm,footer-descent:5.35mm,header:context {
    let odd=calc.odd(here().page())
    block(width:100%,stroke:(bottom:.75pt),inset:(bottom:2pt),align(if odd {right}else{left},boxtext(if odd {
      [《民族语文》#if named and filled(value("issue")) {h(4pt);value("issue")}]
    }else{running},sz:9pt,space:10.5pt)))
  },footer:context {
    align(if calc.odd(here().page()){right}else{left},boxtext(str(here().page()),sz:9pt,font:latin-serif))
  })
  
  show footnote:it=>{
    if it.numbering==title-star or it.numbering==mail-star {it}
    else {
      show super:x=>x.body
      it
    }
  }
  set footnote.entry(indent:0pt,separator:line(length:82pt,stroke:.45pt))
  show footnote.entry:set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt)
  show footnote.entry:it=>{
    show super:x=>[#x.body#h(9pt)]
    it
  }
  set heading(numbering:(..n)=>{
    let xs=n.pos()
    if xs.len()==1 {numbering("一",xs.first())}
    else if xs.len()==2 {numbering("（一）",xs.last())}
    else if xs.len()==3 {numbering("1.",xs.last())}
    else {numbering("（1）",xs.last())}
  })
  show heading:it=>context {
    let nums=counter(heading).at(it.location())
    let marker=if it.numbering!=none and nums.len()>0 {numbering(it.numbering,..nums)}
    let lvl=it.level
    let content=[#marker#if marker!=none {h(if lvl==1 {20.7pt}else{5.18pt})}#it.body]
    block(sticky:true,width:100%,above:if lvl==1 {pitch}else{0pt},below:if lvl==1 {pitch}else{0pt},
      align(if lvl==1 {center}else{left},boxtext(content,font:if lvl==1 {hei}else if lvl==2 {fang}else{serif},indent:if lvl==1 {0pt}else{20.7pt})))
  }
  set table(align:center,inset:(x:4pt,y:2pt),stroke:none)
  show table:it=>block(stroke:(top:.6pt,bottom:.6pt),it)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(10.35pt))
  show figure.caption:set text(font:fang,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(kind:table):it=>block(width:100%,sticky:true,inset:(left:41.4pt),align(left,it))
  show figure.caption.where(kind:image):set align(center)
  show quote.where(block:true):it=>block(width:100%,inset:(x:20.7pt),boxtext(it.body,font:kai))
  align(center,block(sticky:true,below:pitch,boxtext([
    #text(weight:"bold",meta.title)#if not filled(value("subtitle")) and filled(title-note) {footnote(title-note,numbering:title-star)}
  ],sz:22pt,space:30.5pt)))
  if filled(value("subtitle")) {
    align(center,block(sticky:true,below:pitch,boxtext([——#value("subtitle")#if filled(title-note) {footnote(title-note,numbering:title-star)}],sz:14pt,space:22pt)))
  }
  if authors.len()>0 {
    let people=authors.map(a=>{
      let parts=a.name.clusters()
      let one=if authors.len()==1 and parts.len()==3 and parts.all(x=>x.match(regex("^\\p{Han}$"))!=none) {parts.join("　")}else{a.name}
      [#one#if contacts.len()>0 and a==contacts.first() {
        footnote(contacts.map(p=>{
          let units=p.affiliation_list.map(x=>x.name).filter(filled).dedup().join("、")
          let email=p.at("email",default:none)
          [通讯作者：#p.name#if filled(units) {[，#units]}#if filled(email) {[，#email]}]
        }).join(linebreak()),numbering:mail-star)
      }]
    })
    align(center,block(sticky:true,below:pitch,boxtext(people.join("　"),sz:14pt,font:fang,space:20.25pt)))
  }
  zhband([［提要］],opt("abstract"))
  if kw().len()>0 {zhband([［关键词］],kw().join("　"))}
  v(pitch)
  {
    show:boxtext.with(indent:20.7pt,just:true)
    set text(tracking:-.15pt)
    show regex("[A-Za-z0-9]+"):set text(font:latin-serif,size:10.5pt,tracking:0pt)
    slots.body
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    block(sticky:true,above:pitch,below:4.75pt,boxtext(text(font:hei,weight:"bold",[参考文献])))
    {set text(size:9pt);set par(first-line-indent:0pt);slots.at("bib_manual", default: none)}
    let rank(e)=if e.lang=="zh" {0}else if e.lang in ("ko","ja") {1}else{2}
    let ordered=(0,1,2).map(r=>slots.bib_entries.filter(e=>rank(e)==r)).flatten()
    for e in ordered {
      block(width:100%,breakable:true,below:6.25pt,boxtext([
        #if e.target!=none {[#metadata(none)#label(e.target)]}#e.body
      ],sz:9pt))
    }
  }
  let en-auth=authors.map(a=>a.at("name_en",default:none)).filter(filled)
  if filled(value("title_en")) or "abstract-en" in slots or kw(en:true).len()>0 {
    v(pitch)
    if filled(value("title_en")) {align(center,block(sticky:true,below:4.75pt,boxtext(strong(value("title_en")),font:latin-serif,sz:12pt,lang:"en")))}
    if en-auth.len()>0 {align(center,block(sticky:true,below:pitch,boxtext(strong(en-auth.join(", ")),font:latin-serif,lang:"en")))}
    enband("[Abstract]",opt("abstract-en"))
    if kw(en:true).len()>0 {enband("[Keyword]",kw(en:true).join("  "))}
    if named and filled(value("postal_address")) {
      block(above:pitch,boxtext([（#value("postal_address")）],font:kai))
    }
  }
  if "appendix" in slots {
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        block(above:pitch,boxtext([#appendix-content],indent:20.7pt,just:true))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
