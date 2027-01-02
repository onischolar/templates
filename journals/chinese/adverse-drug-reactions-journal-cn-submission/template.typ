#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let merge(a,b)=if has(a) and has(b){if a==b{a}else{[#a#parbreak()#b]}}else if has(a){a}else{b}
  let named=not meta.is_blind
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false) or (not people.any(x=>x.at("corresponding",default:false)) and a==people.first()){super(sym.ast)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[#super(str(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  if cor.len()==0 and people.len()>0{cor=(people.first(),)}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  let correspondence(en:false)={
    let legacy=if named{if en{m("correspondence_en")}else{merge(m("correspondence"),if has(m("corresponding_name")) or has(m("correspondence_en")){[#m("corresponding_name") #m("correspondence_en")]})}}
    if has(legacy){row([#strong(if en{[Corresponding author: ]}else{[通信作者：]})#legacy],font:if en{latin-serif}else{zh-serif},size:10pt,base:15pt,space:2pt)}
    else if cor.len()>0{
      let items=cor.map(a=>{
        let n=a.at(if en{"name_en"}else{"name"},default:"")
        if not has(n){n=a.name}
        [#n#if has(a.at("email",default:"")){[, Email: #a.email]}]
      })
      row([#strong(if en{[Corresponding author: ]}else{[通信作者：]})#items.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:10pt,base:15pt,space:2pt)
    }
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:14pt,base:20pt,bold:true,sticky:true,space:4pt)
      row(byline(en:true),font:latin-serif,size:11pt,base:16pt)
      row(unitline(en:true),font:latin-serif,size:10pt,base:15pt)
      correspondence(en:true)
    }else{
      row(meta.title,font:zh-strong,size:16pt,base:22pt,bold:true,sticky:true,space:4pt)
      row(byline(),size:11pt,base:16pt)
      row(unitline(),size:10pt,base:15pt)
      correspondence()
      if named and has(m("doi")){row([#strong[DOI：]#m("doi")],size:10pt)}
    }
  }
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=if en{s("abstract-en-"+k)}else{merge(s("abstract-zh-"+k),s("abstract-"+k))}
      if has(c){[#text(font:if en{latin-serif}else{zh-strong},weight:"bold",l)#h(1em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw) or parts.len()>0{
      row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[【Abstract】]}else{[【摘要】]})#if has(raw){raw}#if parts.len()>0{if has(raw){parbreak()};parts.join(parbreak())}],font:if en{latin-serif}else{zh-serif},size:10pt,base:16pt,space:2pt)
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Key words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:10pt,base:16pt)}
    let fund=m(if en{if meta.is_blind{"funding_en_blind"}else{"funding_en"}}else{if meta.is_blind{"funding_blind"}else{"funding"}})
    if has(fund){row([#strong(if en{[Fund program: ]}else{[基金项目：]})#fund],font:if en{latin-serif}else{zh-serif},size:10pt,base:16pt,space:2pt)}
    let reg=if meta.is_blind{s(if en{"trial-registration-en-blind"}else{"trial-registration-blind"})}
      else{merge(m(if en{"registration_en"}else{"registration"}),s(if en{"trial-registration-en"}else{"trial-registration"}))}
    if has(reg){row([#strong(if en{[Trial registration: ]}else{[临床试验注册：]})#reg],font:if en{latin-serif}else{zh-serif},size:10pt,base:16pt,space:2pt)}
  }
  let statement(tag,k,size:8pt)={
    let v=if not meta.is_blind and k=="ethics-statement"{merge(m("ethics"),s(k))}else{s(if meta.is_blind{k+"-blind"}else{k})}
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:"1.1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading:set block(above:9pt,below:5pt,sticky:true)
  set footnote.entry(separator:none)
  show footnote.entry:f=>context {
    if not query(<cadrj-art-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let art-layout(p)=context {
    let start=here()
    counter("cadrj-art-note").update(0)
    {
      show footnote:f=>{
        counter("cadrj-art-note").step()
        context {
          let mark=numbering("a",counter("cadrj-art-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cadrj-art-note>]
        }
      }
      if p.above{p.words;p.captions;p.body}else{p.body;p.captions}
      if p.note!=none{block(above:4pt,align(left,p.note))}
    }
    context {
      for n in query(selector(<cadrj-art-note>).after(start).before(here())){
        block(width:100%,above:3pt,align(left,[#super(n.value.mark) #n.value.body]))
      }
    }
  }
  show:oni-figures.with(layout:art-layout,translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5.25pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
  titles();abs();titles(en:true);abs(en:true)
    if has(s("introduction")){s("introduction")}
    if has(s("body")){s("body")}
    statement([伦理审批及知情同意：],"ethics-statement",size:10pt)
    if has(s("appendix")){appendices(s("appendix"))}
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[志谢]#h(1em)#s("acknowledgements")],size:10pt,space:2pt)}
    let coi=if meta.is_blind{s("competing-interests-blind")}else{merge(m("conflict"),s("competing-interests"))}
    row([#strong[利益冲突：]#if has(coi){coi}],space:2pt)
    let contrib=if meta.is_blind{s("author-contributions-blind")}else{merge(m("contributions"),s("author-contributions"))}
    if m("article_type",d:"research")=="research" or has(contrib){row([#strong[作者贡献声明：]#if has(contrib){contrib}],space:2pt)}
    statement([生成式AI使用声明：],"ai-disclosure",size:10pt)
  refs()
  if named and has(m("author_bio")){row([#strong[作者简介：]#m("author_bio")],size:10pt,space:2pt)}
}
