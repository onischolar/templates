#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:18.7pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:18.7pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level>=3{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:12pt)
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare that there is no conflict of interest.]}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}
  let langs=(
    aa:[Afar],ab:[Abkhazian],ae:[Avestan],af:[Afrikaans],ak:[Akan],am:[Amharic],an:[Aragonese],ar:[Arabic],"as":[Assamese],av:[Avaric],ay:[Aymara],az:[Azerbaijani],ba:[Bashkir],be:[Belarusian],bg:[Bulgarian],bh:[Bihari languages],bi:[Bislama],bm:[Bambara],bn:[Bengali],bo:[Tibetan],br:[Breton],bs:[Bosnian],ca:[Catalan],ce:[Chechen],ch:[Chamorro],co:[Corsican],cr:[Cree],cs:[Czech],cu:[Church Slavic],cv:[Chuvash],cy:[Welsh],da:[Danish],
    de:[German],dv:[Divehi],dz:[Dzongkha],ee:[Ewe],el:[Greek],en:[English],eo:[Esperanto],es:[Spanish],et:[Estonian],eu:[Basque],fa:[Persian],ff:[Fulah],fi:[Finnish],fj:[Fijian],fo:[Faroese],fr:[French],fy:[Western Frisian],ga:[Irish],gd:[Gaelic],gl:[Galician],gn:[Guarani],gu:[Gujarati],gv:[Manx],ha:[Hausa],he:[Hebrew],hi:[Hindi],ho:[Hiri Motu],hr:[Croatian],ht:[Haitian],hu:[Hungarian],hy:[Armenian],hz:[Herero],
    ia:[Interlingua (International Auxiliary Language Association)],id:[Indonesian],ie:[Interlingue],ig:[Igbo],ii:[Sichuan Yi],ik:[Inupiaq],io:[Ido],"is":[Icelandic],it:[Italian],iu:[Inuktitut],ja:[Japanese],jv:[Javanese],ka:[Georgian],kg:[Kongo],ki:[Kikuyu],kj:[Kuanyama],kk:[Kazakh],kl:[Kalaallisut],km:[Central Khmer],kn:[Kannada],ko:[Korean],kr:[Kanuri],ks:[Kashmiri],ku:[Kurdish],kv:[Komi],kw:[Cornish],ky:[Kirghiz],la:[Latin],lb:[Luxembourgish],lg:[Ganda],li:[Limburgan],ln:[Lingala],
    lo:[Lao],lt:[Lithuanian],lu:[Luba-Katanga],lv:[Latvian],mg:[Malagasy],mh:[Marshallese],mi:[Maori],mk:[Macedonian],ml:[Malayalam],mn:[Mongolian],mr:[Marathi],ms:[Malay],mt:[Maltese],my:[Burmese],na:[Nauru],nb:[Norwegian],nd:[Ndebele, North],ne:[Nepali],ng:[Ndonga],nl:[Dutch],nn:[Norwegian],no:[Norwegian],nr:[Ndebele, South],nv:[Navajo],ny:[Chichewa],oc:[Occitan (post 1500)],oj:[Ojibwa],om:[Oromo],"or":[Oriya],os:[Ossetian],pa:[Panjabi],pi:[Pali],
    pl:[Polish],ps:[Pushto],pt:[Portuguese],qu:[Quechua],rm:[Romansh],rn:[Rundi],ro:[Romanian],ru:[Russian],rw:[Kinyarwanda],sa:[Sanskrit],sc:[Sardinian],sd:[Sindhi],se:[Northern Sami],sg:[Sango],si:[Sinhala],sk:[Slovak],sl:[Slovenian],sm:[Samoan],sn:[Shona],so:[Somali],sq:[Albanian],sr:[Serbian],ss:[Swati],st:[Sotho, Southern],su:[Sundanese],sv:[Swedish],sw:[Swahili],ta:[Tamil],te:[Telugu],tg:[Tajik],th:[Thai],ti:[Tigrinya],
    tk:[Turkmen],tl:[Tagalog],tn:[Tswana],to:[Tonga (Tonga Islands)],tr:[Turkish],ts:[Tsonga],tt:[Tatar],tw:[Twi],ty:[Tahitian],ug:[Uighur],uk:[Ukrainian],ur:[Urdu],uz:[Uzbek],ve:[Venda],vi:[Vietnamese],vo:[Volapük],wa:[Walloon],wo:[Wolof],xh:[Xhosa],yi:[Yiddish],yo:[Yoruba],yue:[Cantonese],za:[Zhuang],zh:[Chinese],zu:[Zulu],
  )
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,[References])
    if has(s("bib_manual")){s("bib_manual");parbreak()}
    oni-bib-default(mode:"hanging",leading:lead,entry-spacing:lead,entries:slots.bib_entries.map(e=>if e.lang in ("en",) or e.lang in ("","und"){e}else{(..e,body:[#e.body #langs.at(e.lang,default:e.lang).])}))
  }
  let ai-note=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let ai-value=if has(ai-note){ai-note}else if g("ai_status")=="none"{[No AI or LLM tools were used in preparing this manuscript.]}
  let decls()={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"));field([Funding programme],s("funding-program"));field([Principal investigator],s("funding-investigator"))}
    heading(numbering:none,[Funding])
    let funding=if named{fund}else if has(s("funding-blind")){s("funding-blind")}else if g("funding_status")=="none"{fund}
    if has(funding){funding;parbreak()}
    heading(numbering:none,[Declaration of Conflicting Interests])
    if has(conflict-value){conflict-value;parbreak()}
  }
  let title-page()={
    title()
    if named{
      let degrees=if has(g("author_degrees")){g("author_degrees").split(regex(";\s*"))}else{()}
      if authors.len()>0{
        authors.enumerate().map(((i,a))=>[#a.name#if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]).join([; ])
        parbreak()
      }
      if degrees.len()!=authors.len(){pair([Academic degrees],g("author_degrees"))}
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([ORCID],a.at("orcid",default:""))}
      pair([Address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      if has(g("correspondence_email")) and not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
      for a in authors.filter(a=>not a.at("corresponding",default:false) and has(a.at("orcid",default:""))){pair([ORCID — #a.name],a.at("orcid",default:""))}
      field([Additional author contacts],s("author-contacts"))
    }
    pair([Character count],g("word_count"))
    pair([Running title],g("running_title"))
    decls()
  }
  let abstracts()={
    let objectives=if has(s("abstract-background")) and has(s("abstract-objective")){[#s("abstract-background") #s("abstract-objective")]}else if has(s("abstract-background")){s("abstract-background")}else{s("abstract-objective")}
    let groups=(([Material and Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"))
    if has(objectives) or has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      pair([Objectives],objectives)
      for (lab,k) in groups{pair(lab,s(k))}
      pair([Conclusions],s("abstract-conclusions"))
      }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join(", "))}
  }
  let sections()={
    set par(first-line-indent:0pt,spacing:8.7pt)
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],)),([Material and Methods],"methods",([Patients and Methods],[Materials and Methods],[Material and Methods],[Methods],[Method])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Limitations of the Study],"limitations",([Limitations of the Study],[Study Limitations],[Limitations])),([Conclusion],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([Statistics],s("statistics"),level:2)
      field([AI in the research],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair([Trial registration],g("trial_registration"))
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
    let emitted=()
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      let group=idx.position(v=>v==i)
      if group!=none and group>2{
        for n in range(2,group){if idx.at(n)==none and n not in emitted{field(groups.at(n).first(),s(groups.at(n).at(1)));emitted.push(n)}}
      }
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    parbreak()
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none and i not in emitted{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{[is supplied separately. Choose Separate tables.]}else{[is supplied separately. Choose Separate figures.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("tables","figures") and i>0 or kind in (table,image) and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #if not caption-only{p.title}])}
      if kind==table{
        cap
        if not legend{
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=numbering("a",counter("local-table-notes").get().first())
                [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<local-table-note>]}
            };p.body}
            if p.note!=none{block(p.note)}
            context for item in query(<local-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
          }
        }
      }
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none and not caption-only{block(p.translated)}
      if (not legend and (not caption-only or kind==table or mode=="figures")) or (legend and kind==image){
        if kind!=table and p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #[Appendix] #numbering("1",ns.pos().first()).]}else{numbering("1.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#[Appendix]]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("1.1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("1.1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([Supplementary material],s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="highlights"{title();field([Highlights],s("highlights"))}
  else if mode=="supplement"{set page(numbering:none);title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends",caption-only:false)
    if mode in ("figures","legends"){field([Figure legends],s("figure-legends"))}
  }
  else{
    if mode=="complete"{title-page()}
    else{title();if named and authors.len()>0{authors.map(a=>a.name).join([; ]);parbreak();for u in orgs{u;parbreak()}}}
    let abstract-present=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions").any(k=>has(s(k)))
    if abstract-present{if mode=="complete"{pagebreak(weak:true)};abstracts()}
    else if meta.keywords_list.len()>0{abstracts()}
    if has(s("body")) or has(s("introduction")) or has(s("methods")) or has(s("results")) or has(s("discussion")) or has(s("conclusion")){pagebreak(weak:true)}
    capture({sections();s("tables");s("figures")})
    field([AI disclosure],ai-value)
    field([Data availability],s(if named{"data-availability"}else{"data-availability-blind"}))
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
    refs()
    if mode=="complete"{replay(table)}
    if mode=="complete"{field([Figure legends],s("figure-legends"));replay(image)}
    if mode=="complete"{supplement();field([Highlights],s("highlights"))}
    else if ("appendix","supplementary").any(k=>has(s(k))){[Supporting files, including appendices, are submitted separately. Choose Supplementary material.];parbreak()}
    if mode=="main" and named{
      if ("acknowledgements","funding","competing-interests","funding-program","funding-investigator","author-contributions").any(k=>has(s(k))){[Title page information is supplied separately. Choose Title page.];parbreak()}}
    if mode=="main" and has(s("highlights")){[Choose Highlights to view the highlights for the Editorial System.];parbreak()}
    if mode=="main" and has(s("figure-legends")){[Figure legends are supplied with Separate figures or Figure legends.];parbreak()}
  }
}
