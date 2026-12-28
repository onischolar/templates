#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let entries=if named{g("affiliation_lines").split("\n").filter(x=>x!="").map(x=>x.split("|"))}else{()}
  let known=entries.map(x=>x.first()).filter(x=>x!="").dedup()
  let blocks(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=aa.map(blocks).flatten().dedup()
  let fmt(c,s:12pt,face:zh-serif,w:"regular")=text([#c],size:s,font:face,weight:w)
  let flush(c)=block(width:100%,{set par(first-line-indent:0pt,spacing:0pt);c})
  let middle(c)=align(center,flush(c))
  let limit(s,n)=if s==none{""}else if s.clusters().len()>n{s.clusters().slice(0,n - 1).join()+"…"}else{s}
  let short=if g("short_title")==""{meta.title}else{g("short_title")}
  let header=context{
    let p=here().page();let folio=counter(page).display("1")
    set text(font:zh-serif,size:11pt)
    if p==1{
      middle(fmt([运筹学学报（中英文）],s:12pt,w:"bold"))
      middle([Operations Research Transactions])
      v(2pt);line(length:100%,stroke:.5pt);v(2pt);line(length:100%,stroke:.5pt)
    }else{
      let even=calc.even(p)
      let run=if even{limit(aa.map(a=>a.name).join(", "),32)}else{limit(short,36)}
      grid(columns:(18mm,1fr,18mm),align:(left,center,right),if even{folio}else{[]},run,if even{[]}else{folio})
      v(2pt);line(length:100%,stroke:.5pt)
    }
  }
  set page(paper:"a4",margin:25mm,header:header,header-ascent:3mm,footer:none)
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(size:12pt,font:zh-serif,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:4.6pt,spacing:4.6pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context block(sticky:true,above:11pt,below:6pt,flush(fmt(
    [#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(1em)}#it.body],
    s:if it.level==1{14pt}else{12pt},face:zh-sans,w:"bold")))
  set math.equation(numbering:"(1)",number-align:end)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  let translation(f,k,label)=context if f.numbering!=none{
    let sel=figure.where(kind:f.kind)
    let j=query(sel).position(x=>x.location()==f.location())
    let english=g(k).split("\n").at(j,default:"")
    if english!=""{
      let n=counter(sel).at(f.location()).first()
      middle(fmt([#label #numbering(f.numbering,n)#h(.7em)#english],s:10.5pt,face:latin-serif))
    }
  }
  show figure.where(kind:image):f=>{
    show figure.caption:c=>[#c#translation(f,"figures_en","Fig.")]
    f
  }
  show figure.where(kind:table):f=>{
    show figure.caption:c=>block(sticky:true,[#c#translation(f,"tables_en","Table")])
    f
  }
  set table(stroke:(_,y)=>(top:if y==0{.55pt}else{none},bottom:if y==0{.55pt}else{none}),inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:t=>block(breakable:t.children.len()>24,stroke:(bottom:.55pt),t)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set super(typographic:false,baseline:-2pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==metadata and e.value=="ort-intro"{link(e.location(),[引言])}else{r}
  }
  show link:l=>{show regex("\\S{38,}"):x=>x.text.clusters().chunks(8).map(y=>y.join()).join(sym.zws);l}
  let legend(l,b,en:false)=flush([#fmt(l,face:if en{latin-serif}else{zh-sans},w:"bold")#h(.45em)#b])
  let people(en:false)={
    let ns=aa.filter(a=>not en or a.at("name_en",default:"")!="")
    let author(a)={
      let idx=blocks(a).map(u=>str(units.position(w=>w==u)+1)).join(",")
      let mark=idx+(if a.at("corresponding",default:false){"†"}else{""})
      [#a.at(if en{"name_en"}else{"name"})#if mark!=""{super(mark)}]
    }
    if ns.len()>0{middle(fmt(ns.map(author).join(", "),s:14pt,face:if en{latin-serif}else{zh-fangsong}))}
  }
  let note={
    if named and g("funding")!=""{flush([\* 基金项目: #g("funding")#if g("funding_en")!=""{[; #g("funding_en")]}])}
    for (i,u) in units.enumerate(){
      let item=entries.find(x=>x.first()==u)
      let translated=aa.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")
      let en=if item!=none{item.at(1,default:"")}else if translated!=none{translated}else{""}
      flush([#(i+1). #u#if en!=""{[; #en]}])
    }
    let emails=aa.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="").map(a=>link("mailto:"+a.email,a.email))
    if emails.len()>0{flush([† 通信作者 E-mail: #emails.join(", ")])}
  }
  middle(fmt([#meta.title#if named and g("funding")!=""{super[\*]}],s:17pt,w:"bold"));v(6pt)
  people()
  if named and (g("funding")!="" or units.len()>0 or aa.any(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")){footnote(numbering:n=>none,note);counter(footnote).update(0)}
  if "abstract" in slots{legend([摘要],slots.abstract)}
  if meta.keywords_list.len()>0{legend([关键词],meta.keywords_list.join("；"))}
  if g("clc")!=""{legend([中图分类号],g("clc"))}
  if g("msc")!=""{legend([2010 数学分类号],g("msc"))}
  if g("title_en")!=""{v(8pt);middle(fmt([#g("title_en")#if named and g("funding")!=""{super[\*]}],s:17pt,face:latin-serif,w:"bold"))}
  people(en:true)
  if "abstract-en" in slots{legend([Abstract],slots.at("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{legend([Keywords],meta.keywords_en_list.join("; "),en:true)}
  if g("clc")!=""{legend([Chinese Library Classification],g("clc"),en:true)}
  if g("msc")!=""{legend([2010 Mathematics Subject Classification],g("msc"),en:true)}
  v(12pt)
  let body=if slots.body.has("children"){slots.body.children}else{(slots.body,)}
  let first=body.position(x=>x.func()==heading and x.depth==1)
  if first!=none and body.at(first).body.at("text",default:"") == "引言"{
    let anchor=body.at(first).at("label",default:none)
    body.slice(0,first).join()
    if anchor!=none{[#metadata("ort-intro")#anchor]}
    body.slice(first+1).join()
  }else{slots.body}
  if "appendix" in slots{render-appendix(slots.appendix)}
  if named and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.at("bibliography",default:none) not in (none,[]){heading(numbering:none)[参 考 文 献];render-bib(slots.bibliography,size:10.5pt,leading:3pt)}
}
