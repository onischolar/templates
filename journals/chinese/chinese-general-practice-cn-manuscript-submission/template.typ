#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let review=meta.at("manuscript_kind",default:"")=="review"
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:10.5pt,pitch:15pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let registry=meta.at("affiliations",default:())
  let unit-names=registry.map(x=>x.name)
  let split(s)=if s==""{()}else if s in unit-names{(s,)}else{
    let first=unit-names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", "))
    if first==none{s.split(regex("[;；] *")).filter(x=>x!="")}else{(first,)+split(s.slice(first.len()+2))}
  }
  let units(a)=split(a.at("affiliation",default:""))
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)=if authors.len()>0{
    let nn=if en{"name_en"}else{"name"}
    let corr=m("corresponding").split(regex("[，,] *"))
    let nnames=authors.enumerate().map(((i,a))=>{
      let n=a.at(nn,default:"")
      let ix=units(a).dedup().map(u=>str(us.position(x=>x==u)+1))
      let mark=ix.join(",")+(if str(i+1) in corr{ "*"}else{""})
      if n!=""{
        [#n#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if nnames.len()>0{plain(nnames.join(if en{", "}else{"，"}),font:cn,edge:left)}
    if not en and not blind{note([基金项目：],"funding")}
    for (i,u) in us.enumerate(){
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let txt=if not en{u}else if provided!=none{provided.name_en}else{
        authors.map(a=>{
          let ix=units(a).position(x=>x==u)
          if ix==none{""}else{a.at("affiliation_en",default:"").split(regex("[;；] *")).at(ix,default:"")}
        }).find(x=>x!="")
      }
      if txt not in ("",none){plain([#(i+1). #txt],font:if en{latin-serif}else{cn},style:"normal")}
    }
  }
  let abstract(en:false)={
    let d=s(if en{"abstract-en"}else{"abstract"})
    let list=(("background","objective","methods","results","conclusions"),if en{
      ("Background","Objective","Methods","Results","Conclusion")
    }else{("背景","目的","方法","结果","结论")})
    let a=list.first().zip(list.last()).map(((k,label))=>{
      let part=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if part!=[]{[#strong(label)　#part]}
    }).filter(x=>x!=none)
    let bk=m(if en{"background_en"}else{"background"})
    let intro=if not review and bk!="" and s("abstract-"+(if en{"en"}else{"zh"})+"-background")==[]{
      [#strong(if en{"Background"}else{"背景"})　#bk　]
    }
    let result=if not review and a.len()>0{[#intro#a.join([　])]}else{d}
    if result!=[]{plain([#strong(if en{[【Abstract】]}else{[【摘要】]})　#result])}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:12.7mm,header:none,numbering:"1",number-align:center,footer-descent:3mm)
  let fs=10.5pt
  let step=15pt
  set text(font:cn,size:fs,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:step - fs,spacing:step - fs,first-line-indent:(amount:2em,all:true),justify:true)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  plain(meta.title,fs:14pt,pitch:15pt,weight:"bold",edge:center)
  bylines()
  if not blind{note([\*通信作者：],"contact")}
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[【关键词】]　#meta.keywords_list.join("；")])}
  if m("title_en")!=""{v(5pt);plain(m("title_en"))}
  bylines(en:true)
  if not blind{note([\*Corresponding author：],"contact_en",en:true)}
  abstract(en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】]　#meta.keywords_en_list.join(if review{"；"}else{"，"})])}
  if s("abstract")!=[] or s("abstract-en")!=[]{v(6pt)}
  let body=slots.body
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..a)=>{
    let p=a.pos();let n=p.first() - if intro{1}else{0}
    if intro and p.len()==1 and n==0{[]}
    else if p.len()<=3{numbering("1.1",n,..p.slice(1))}
    else{numbering("（1）",p.last())}
  })
  show heading:t=>context {
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==first.body){
      block(sticky:true,above:if t.depth==1{7pt}else{4pt},below:3pt,plain([#if n!=[]{[#n#h(.999em)]}#t.body],weight:if t.depth==1{"bold"}else{"regular"}))
    }
  }
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption: c=>block(width:100%,sticky:c.kind==table,align(left,c))
  show figure.caption:set text(font:cn,size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  set table(stroke:none,inset:(x:2.2pt,y:2.4pt),align:center)
  show table:set text(size:fs,font:cn)
  show table:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  let records(k,n)=m(k).split("
").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show figure.where(kind:image):f=>context{
    let notes={for r in records("figure_notes",num(f)){plain(r.last(),edge:center)}}
    show block.where(above:.35em):part=>{
      show regex("\\([a-z]\\)"):it=>upper(it.text)
      part
    }
    show figure.caption.where(position:bottom):c=>context {
      notes
      show block.where(above:.35em):v=>if v.body.func()==align{v}else{
        plain([Figure #num(f)　#v.body],edge:left)
      }
      c
    }
    f

  }
  show figure.where(kind:table):f=>{
    let seq=f.body.at("children",default:())
    let paired=seq.len()==2 and seq.first().func()==table
    show block.where(above:.35em):v=>if not paired or v.body.func()==align{v}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(left,{
      c
      if paired {
        show block.where(above:.35em):v=>if v.body.func()!=align{context plain([Table #num(f)　#v.body],edge:left)}
        seq.last()
      }
    }))
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:t.columns,align:center+horizon,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    f
    context{for r in records("table_notes",num(f)){plain(r.last(),edge:center)}}
  }
  if not blind{note([伦理审批：],"ethics")}
  if blind{note([伦理审批：],"ethics_blind")}
  body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block:true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if s("appendix")!=[]{ render-appendix(s("appendix")) }
  if not blind and s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")])}
  note([作者贡献：],if blind{"contributions_blind"}else{"contributions"})
  let conflict=m(if blind{"conflict_blind"}else{"conflict"})
  if conflict!=""{plain(conflict)}
  if not blind{
    let ids=m("orcid_items").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if ids.len()>0{plain([ORCID：]);for x in ids{plain([#x.first()：#if x.last().starts-with("https://"){link(x.last())}else{x.last()}])}}
  }
  note([生成式人工智能使用声明：],if blind{"aigc_blind"}else{"aigc"})
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true,plain([参考文献]))
    manual-and-structured-bib(slots,entries:slots.bib_entries,leading:step - fs,entry-spacing:step - fs)
  }
}
