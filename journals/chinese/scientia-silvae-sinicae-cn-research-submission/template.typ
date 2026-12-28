#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let a=if b{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let body-size=10.5pt
  let pitch=12.6pt
  let bands=meta.at("affiliations",default:())
  let affiliation(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let places=a.map(affiliation).flatten().dedup()
  let corresponding=get("corresponding").split(regex("[,，] *")).dedup().filter(x=>x in range(1,a.len()+1).map(str))
  let responsive=corresponding.slice(0,calc.min(2,corresponding.len()))
  let row(c,n:10.5pt,step:12.6pt,font:cn,align-to:left,bold:false,lag:0pt,j:false)=if c!=[]{
    block(width:100%,above:lag,{
      set text(size:n,font:font,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:step - n,spacing:step - n,justify:j)
      align(align-to,c)
    })
  }
  let field(tag,c,en:false)=if c not in ([],none,""){
    row([#text(tag,font:if en{latin-serif}else{hei},weight:"bold")#c],n:9pt,
      step:if en{12pt}else{15pt},font:if en{latin-serif}else{cn},j:true)
  }
  let credits(en:false)={
    let nk=if en{"name_en"}else{"name"}
    let authors=a.enumerate().map(((i,x))=>{
      let real=x.at(nk,default:"")
      let ns=if places.len()>1{affiliation(x).dedup().map(u=>str(places.position(q=>q==u)+1))}else{()}
      let mark=ns.join(",")+(if str(i+1) in responsive{"*"}else{""})
      if real!=""{
        let nice=if not en and real.clusters().len()==2 and real.contains(regex("^[\p{Han}]{2}$")){real.clusters().join("　")}else{real}
        [#nice#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if authors.len()>0{row(authors.join("　"),n:if en{9pt}else{12pt},step:16pt,align-to:center,lag:6pt)}
    let us=places.enumerate().map(((i,z))=>{
      let mapped=bands.find(x=>x.name==z)
      let val=if not en{z}else if mapped!=none{mapped.at("name_en",default:"")}else{
        a.map(x=>x.at("affiliation_list",default:())).flatten().filter(v=>v.at("name",default:"")==z).map(v=>v.at("name_en",default:"")).find(x=>x!="")
      }
      if val not in (none,""){[#if places.len()>1{[#(i+1). ]}#val]}
    }).filter(x=>x!=none)
    if us.len()>0{row([( #us.join(if en{"; "}else{"； "}) )],n:7.5pt,step:10pt,
      font:if en{latin-serif}else{cn},align-to:center,lag:4pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center,header:none,footer-descent:6mm)
  set text(size:body-size,font:cn,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  let notes=if b{()}else{
    (([基金项目：],get("funding")),([通信作者电子邮箱：],get("contact"))).filter(((_,c))=>c!="")
  }
  show footnote.entry:set text(font:cn,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  let title-note=if notes.len()>0{footnote(numbering:_=>"*",notes.map(((k,v))=>[#k#v]).join([。 ]))}
  row([#meta.title#title-note],n:22pt,step:33pt,align-to:center)
  if notes.len()>0{counter(footnote).update(0)}
  credits()
  let abstract-frag(lang)={
    let ks=if lang=="zh"{("目的","方法","结果","结论")}else{("Objective","Method","Result","Conclusion")}
    let res=ks.zip(("objective","method","result","conclusion")).map(((name,key))=>{let val=s("abstract-"+lang+"-"+key);if val!=[]{[【#name】#val]}}).filter(x=>x!=none)
    if res.len()==0{s(if lang=="zh"{"abstract"}else{"abstract-en"})}else{res.join([ ])}
  }
  v(6pt);field([摘　要：],abstract-frag("zh"))
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  let codes=((get("clc"),[中图分类号：]),(get("doc_code"),[文献标识码：])).filter(((t,_))=>t!="").map(((t,k))=>[#k#text(t,font:latin-serif)])
  if codes.len()>0{row(codes.join([　]),n:9pt,step:12pt)}
  if get("title_en")!=""{row(text(get("title_en"),font:latin-serif),n:12pt,step:16pt,align-to:center,lag:6pt)}
  credits(en:true)
  field([Abstract: ],abstract-frag("en"),en:true)
  if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("；"),en:true)}
  v(6.3pt)
  let items=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first-head=items.find(x=>x.func()==heading and x.depth==1)
  let introductory=first-head!=none and first-head.body in ([引言],[前言],[绪论],[导言],[Introduction])
  set heading(numbering:(..args)=>{
    let p=args.pos();let n=p.first() - if introductory{1}else{0}
    if n < 1  and p.len()==1{[]}
    else if p.len()>=5{numbering("（1）",p.last())}
    else if n < 1 {numbering("1.1",0,..p.slice(1))}
    else{numbering("1.1",n,..p.slice(1))}
  })
  show heading:t=>context{
    let x=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (introductory and t.depth==1 and x==[] and t.body==first-head.body){
      block(sticky:true,below:if t.depth < 3 {2pt}else{0.5pt},above:if t.depth==1{7.8pt}else{3.5pt},
        row([#if x!=[]{[#x#h(.5em)]}#t.body],font:if t.depth <= 2 {hei}else{cn},bold:t.depth <= 2 ))
    }
  }
  let records(k)=get(k).split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.last()!="")
  let lookup(k,n)=records(k).find(x=>x.first()==n)
  let fig-no(f)=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:7.5pt,font:cn)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context {
          row([Fig. #fig-no(f)#h(.5em)#t.body],n:7.5pt,step:12pt,font:latin-serif,align-to:center)
        }
      }
      c
    }
    f
    context{
      let n=fig-no(f)
      let extra=lookup("figure_notes",n)
      if extra!=none{row(extra.last(),n:7.5pt,step:10pt,lag:1pt)}
    }
  }
  show figure.where(kind:table):f=>{
    let body=if f.body.func()==[].func(){f.body.children}else{()}
    let paired=body.len()==2 and body.first().func()==table
    show block.where(above:.35em):x=>if not paired or x.body.func()==align{x}
    show figure.caption:c=>context{
      let n=fig-no(f);let unit=lookup("table_units",n);let note=lookup("table_notes",n)
      row([表#n#h(.5em)#c.body#if note!=none{super("①")}],n:7.5pt,step:12pt,align-to:center)
      if unit!=none and not paired{row(unit.last(),n:7.5pt,step:10pt,align-to:right)}
    }
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let trans=table.cell(colspan:hd.children.len(),inset:0pt,context if paired and here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context row([Tab. #fig-no(f)#h(.5em)#it.body],n:7.5pt,step:12pt,font:latin-serif,align-to:center)
          }
          body.last()
          let u=lookup("table_units",fig-no(f))
          if u!=none{row(u.last(),n:7.5pt,step:10pt,align-to:right)}
        })
        table(columns:t.columns,align:t.align,table.header(trans,table.hline(stroke:.8pt),..hd.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    f
    context{
      let note=lookup("table_notes",fig-no(f))
      if note!=none{row([① #note.last()],n:7.5pt,step:10pt,lag:1pt)}
    }
  }
  set table(stroke:none,inset:(x:2.2pt,y:2.3pt),align:center)
  show table:set text(size:7.5pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):it=>it.text.clusters().chunks(12).map(x=>x.join("")).join(sym.zws)
  slots.body
  if not b and s("acknowledgements")!=[]{v(5pt);row([致谢],bold:true,font:hei);s("acknowledgements")}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if s("appendix")!=[]{
    v(6pt)
    render-appendix(s("appendix"),heading-style:v=>row(v,bold:true,font:hei))
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    v(7.8pt);block(sticky:true,row([参 考 文 献],bold:true,align-to:center));v(3pt)
    set text(size:7.5pt)
    {set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt);slots.at("bib_manual", default: none)}
    oni-bib-default(entries:bib.map(e=>{
      let t=lookup("reference_translation",e.key)
      if e.lang=="zh" and t!=none{
        e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])
      }
      e
    }),leading:2.5pt,entry-spacing:2.5pt)
  }
}
